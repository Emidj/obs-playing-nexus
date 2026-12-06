// SPDX-License-Identifier: MIT
// Read-only diagnostic. Uses the exact production reader, no injected code or process writes.
#include "playing/providers/rekordbox-live.hpp"
#include <windows.h>
#include "position-telemetry.hpp"
#include <cstring>
#include <tlhelp32.h>
#include <bcrypt.h>
#include <algorithm>
#include <array>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <map>
#include <sstream>
#include <string>
#include <thread>
#include <vector>
namespace fs=std::filesystem;
namespace rb=playing::providers::rekordbox;
namespace vd=playing::providers::virtualdj;
std::string hashFile(const fs::path &path){
 std::ifstream input(path,std::ios::binary);if(!input)return "unavailable";
 BCRYPT_ALG_HANDLE alg=nullptr;BCRYPT_HASH_HANDLE hash=nullptr;
 if(BCryptOpenAlgorithmProvider(&alg,BCRYPT_SHA256_ALGORITHM,nullptr,0)<0)return "unavailable";
 DWORD size=0,got=0;BCryptGetProperty(alg,BCRYPT_OBJECT_LENGTH,reinterpret_cast<PUCHAR>(&size),sizeof(size),&got,0);std::vector<unsigned char> object(size);
 if(BCryptCreateHash(alg,&hash,object.data(),size,nullptr,0,0)<0){BCryptCloseAlgorithmProvider(alg,0);return "unavailable";}
 std::array<char,65536> block{};bool ok=true;
 while(input){input.read(block.data(),block.size());const auto bytes=input.gcount();if(bytes>0&&BCryptHashData(hash,reinterpret_cast<PUCHAR>(block.data()),static_cast<ULONG>(bytes),0)<0){ok=false;break;}}
 std::array<unsigned char,32> digest{};ok=ok&&input.eof()&&BCryptFinishHash(hash,digest.data(),static_cast<ULONG>(digest.size()),0)>=0;
 BCryptDestroyHash(hash);BCryptCloseAlgorithmProvider(alg,0);if(!ok)return "unavailable";
 std::ostringstream out;for(auto byte:digest)out<<std::hex<<std::setfill('0')<<std::setw(2)<<unsigned(byte);return out.str();
}
std::string versionOf(const fs::path &path){DWORD ignored=0;auto size=GetFileVersionInfoSizeW(path.c_str(),&ignored);if(!size||size>1048576)return "unavailable";std::vector<char> data(size);if(!GetFileVersionInfoW(path.c_str(),0,size,data.data()))return "unavailable";VS_FIXEDFILEINFO *info=nullptr;UINT length=0;if(!VerQueryValueW(data.data(),L"\\",reinterpret_cast<void **>(&info),&length)||length<sizeof(*info))return "unavailable";return std::to_string(HIWORD(info->dwFileVersionMS))+'.'+std::to_string(LOWORD(info->dwFileVersionMS))+'.'+std::to_string(HIWORD(info->dwFileVersionLS))+'.'+std::to_string(LOWORD(info->dwFileVersionLS));}
struct Handle{HANDLE value=nullptr;explicit Handle(HANDLE h):value(h){}~Handle(){if(value&&value!=INVALID_HANDLE_VALUE)CloseHandle(value);}Handle(const Handle&)=delete;};
struct Process{DWORD pid=0;fs::path path;int elevated=-1;};
int elevation(HANDLE process){HANDLE raw=nullptr;if(!OpenProcessToken(process,TOKEN_QUERY,&raw))return -1;Handle token(raw);TOKEN_ELEVATION value{};DWORD size=0;return GetTokenInformation(token.value,TokenElevation,&value,sizeof(value),&size)?int(value.TokenIsElevated):-1;}
std::vector<Process> processes(const wchar_t *name){std::vector<Process> result;Handle snap(CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS,0));if(snap.value==INVALID_HANDLE_VALUE)return result;PROCESSENTRY32W row{};row.dwSize=sizeof(row);if(Process32FirstW(snap.value,&row))do{if(_wcsicmp(row.szExeFile,name))continue;Process p;p.pid=row.th32ProcessID;Handle h(OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION,FALSE,p.pid));if(h.value){std::wstring path(32768,L'\0');DWORD size=static_cast<DWORD>(path.size());if(QueryFullProcessImageNameW(h.value,0,path.data(),&size)){path.resize(size);p.path=path;}p.elevated=elevation(h.value);}result.push_back(p);}while(Process32NextW(snap.value,&row));return result;}
const char *processIssue(vd::ProcessIssue issue){switch(issue){case vd::ProcessIssue::None:return "NONE";case vd::ProcessIssue::Missing:return "PROCESS_NOT_FOUND";case vd::ProcessIssue::Multiple:return "MULTIPLE_REKORDBOX_PROCESSES";case vd::ProcessIssue::Access:return "PROCESS_ACCESS_FAILED";case vd::ProcessIssue::Version:return "VERSION_NOT_ACCEPTED";case vd::ProcessIssue::Architecture:return "ARCHITECTURE_OR_MODULE_INVALID";default:return "READ_FAILED";}}
const char *readIssue(rb::ReadIssue issue){switch(issue){case rb::ReadIssue::None:return "NONE";case rb::ReadIssue::Searching:return "SEARCHING";case rb::ReadIssue::Unavailable:return "LAYOUT_UNAVAILABLE";case rb::ReadIssue::Version:return "VERSION_NOT_ACCEPTED";case rb::ReadIssue::ChangedSnapshot:return "SNAPSHOT_CHANGED";case rb::ReadIssue::AmbiguousMaster:return "MULTIPLE_MASTER_DECKS";default:return "UNKNOWN";}}
struct CountedMemory final:vd::Memory {
 vd::ProcessMemory &real;unsigned long long reads=0,failed=0;DWORD lastError=0;
 std::map<std::uint64_t,std::pair<unsigned,CounterTelemetry>> counters;
 std::map<std::uint64_t,std::array<CounterTelemetry,64>> nearby;unsigned overflow=0;
 const std::chrono::steady_clock::time_point start=std::chrono::steady_clock::now();
 explicit CountedMemory(vd::ProcessMemory &r):real(r){}
 bool read(std::uint64_t at,void *data,std::size_t size)override{
  ++reads;SetLastError(0);bool ok=real.read(at,data,size);const DWORD error=GetLastError();if(!ok){++failed;lastError=error;}
  // The unchanged production reader requests exactly four bytes only for core+0x20.
  // Probe an adjacent eight-byte interpretation for diagnostics, never as track state.
  if(ok&&size==4){auto found=counters.find(at);if(found==counters.end()&&counters.size()<16)found=counters.emplace(at,std::make_pair(static_cast<unsigned>(counters.size()+1),CounterTelemetry{})).first;
   if(found==counters.end()){++overflow;return ok;}std::int32_t value=0;std::memcpy(&value,data,4);double candidate=0;std::optional<double> measured;
   if(real.read(at,&candidate,sizeof(candidate))&&std::isfinite(candidate)&&candidate>=-3600000&&candidate<=604800000)measured=candidate;
   const double time=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();
   found->second.second.observe(value,time,measured);
   std::array<char,256> numericRegion{};
   if(at>=65568&&real.read(at-0x20,numericRegion.data(),numericRegion.size())){
    auto &fields=nearby[at];for(unsigned offset=0x20;offset+4<=numericRegion.size();offset+=4){
     if(offset==0x20)continue;std::int32_t sample=0;std::memcpy(&sample,numericRegion.data()+offset,4);
     if(sample>=-3600000&&sample<=604800000)fields[offset/4].observe(sample,time);
    }
   }
  }return ok;
 }
 void report(std::ostream &out)const{out<<"CounterProbe.Count="<<counters.size()<<"\nCounterProbe.Overflow="<<overflow<<'\n';for(const auto &entry:counters){const auto &c=entry.second.second;const auto prefix="CounterProbe"+std::to_string(entry.second.first)+".";
  out<<prefix<<"Samples="<<c.samples<<'\n'<<prefix<<"First="<<c.first<<'\n'<<prefix<<"Last="<<c.last<<'\n'<<prefix<<"Minimum="<<c.minimum<<'\n'<<prefix<<"Maximum="<<c.maximum<<'\n'<<prefix<<"Changes="<<c.changes<<'\n'<<prefix<<"ForwardAccepted="<<c.forwardAccepted<<'\n'<<prefix<<"BackwardAccepted="<<c.backwardAccepted<<'\n'<<prefix<<"SmallSteps="<<c.smallSteps<<'\n'<<prefix<<"LargeSteps="<<c.largeSteps<<'\n'<<prefix<<"MinInterval="<<c.minInterval<<'\n'<<prefix<<"MaxInterval="<<c.maxInterval<<'\n'<<prefix<<"DoubleChanges="<<c.doubleChanges<<'\n';
  const auto fields=nearby.find(entry.first);unsigned emitted=0;
  if(fields!=nearby.end())for(unsigned index=9;index<64&&emitted<8;++index){const auto &field=fields->second[index];if(field.samples<20||field.forwardAccepted+field.backwardAccepted<4)continue;++emitted;
   const auto key=prefix+"CandidateOffset"+std::to_string(index*4)+".";
   out<<key<<"Samples="<<field.samples<<'\n'<<key<<"First="<<field.first<<'\n'<<key<<"Last="<<field.last<<'\n'<<key<<"ForwardAccepted="<<field.forwardAccepted<<'\n'<<key<<"BackwardAccepted="<<field.backwardAccepted<<'\n';
  }
  out<<prefix<<"CandidateFields="<<emitted<<'\n';
  if(c.firstDouble)out<<prefix<<"FirstAsDouble="<<std::setprecision(16)<<*c.firstDouble<<'\n';if(c.lastDouble)out<<prefix<<"LastAsDouble="<<std::setprecision(16)<<*c.lastDouble<<'\n';
 }}
};
int wmain(int argc,wchar_t **argv){
 try{
 unsigned seconds=25;bool noPause=false;fs::path output;
 for(int i=1;i<argc;++i){const std::wstring arg=argv[i];if(arg==L"--no-pause")noPause=true;else if(arg==L"--seconds"&&i+1<argc)seconds=std::max(3u,std::min(60u,unsigned(std::stoul(argv[++i]))));else if(arg==L"--output"&&i+1<argc)output=argv[++i];else throw std::runtime_error("Unknown argument");}
 std::wstring self(32768,L'\0');self.resize(GetModuleFileNameW(nullptr,self.data(),static_cast<DWORD>(self.size())));
 SYSTEMTIME now{};GetLocalTime(&now);std::ostringstream stamp;stamp<<now.wYear<<std::setfill('0')<<std::setw(2)<<now.wMonth<<std::setw(2)<<now.wDay<<'-'<<std::setw(2)<<now.wHour<<std::setw(2)<<now.wMinute<<std::setw(2)<<now.wSecond<<'-'<<GetCurrentProcessId();
 if(output.empty())output=fs::path(self).parent_path()/("Playing-NEXUS-Diagnostic-"+stamp.str()+".txt");
 std::ofstream file(output,std::ios::binary);if(!file){output=fs::temp_directory_path()/("Playing-NEXUS-Diagnostic-"+stamp.str()+".txt");file.open(output,std::ios::binary);}if(!file)throw std::runtime_error("Cannot create report");
 std::ostringstream report;report<<"Playing NEXUS Rekordbox diagnostic 1.1 (counter trace)\nTimestamp="<<stamp.str()<<"\nReadOnly=true\nStoresSongNames=false\nDiagnosticElevated="<<elevation(GetCurrentProcess())<<"\nSampleSeconds="<<seconds<<'\n';
 std::wcout<<L"Deja una cancion reproduciendose en Rekordbox. / Keep a song playing.\nDiagnostico de solo lectura; no modifica OBS ni Rekordbox.\n";
 for(const auto &obs:processes(L"obs64.exe")){report<<"OBS.Version="<<versionOf(obs.path)<<"\nOBS.Elevated="<<obs.elevated<<'\n';}
 const auto list=processes(L"rekordbox.exe");report<<"Rekordbox.ProcessCount="<<list.size()<<'\n';for(std::size_t i=0;i<list.size();++i){const auto &p=list[i];report<<"Rekordbox."<<i<<".Version="<<versionOf(p.path)<<"\nRekordbox."<<i<<".Elevated="<<p.elevated<<"\nRekordbox."<<i<<".SHA256="<<hashFile(p.path)<<'\n';Handle h(OpenProcess(PROCESS_QUERY_INFORMATION|PROCESS_VM_READ,FALSE,p.pid));const DWORD error=h.value?0:GetLastError();report<<"Rekordbox."<<i<<".ReadAccess="<<bool(h.value)<<"\nRekordbox."<<i<<".ReadAccessError="<<error<<'\n';}
 const std::array<fs::path,3> modules{fs::path(L"C:/ProgramData/obs-studio/plugins/obs-playing-next/obs-playing-next.dll"),fs::path(L"C:/Program Files/obs-studio/obs-plugins/64bit/obs-playing-next.dll"),fs::path(L"C:/Program Files/obs-studio/plugins/obs-playing-next/obs-playing-next.dll")};
 for(std::size_t i=0;i<modules.size();++i)if(fs::exists(modules[i]))report<<"Playing.Location"<<i<<".SHA256="<<hashFile(modules[i])<<'\n';
 auto connection=vd::discoverExecutable(L"rekordbox.exe",rb::acceptsVersion);report<<"Discovery="<<processIssue(connection.issue)<<'\n';
 std::string result=processIssue(connection.issue);
 if(connection.issue==vd::ProcessIssue::None&&connection.memory){CountedMemory memory(*connection.memory);auto reader=std::make_unique<rb::MemoryReader>(memory,connection.module,connection.version);std::map<std::string,unsigned> issues;std::array<bool,4> manual{},automatic{};unsigned samples=0,withoutMetadata=0,waiting=0;std::atomic<bool> stopping{false};const auto start=std::chrono::steady_clock::now();
 while(std::chrono::steady_clock::now()-start<std::chrono::seconds(seconds)&&connection.memory->alive()){
 const double t=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();const auto read=reader->read(t,stopping);++samples;++issues[readIssue(read.issue)];
 if(read.observation){if(read.observation->playback==playing::core::Playback::Waiting)++waiting;if(read.observation->metadata&&read.deck&&*read.deck>=1&&*read.deck<=4)automatic[*read.deck-1]=true;else ++withoutMetadata;}
 if(samples%5==0)for(unsigned deck=1;deck<=4;++deck){auto value=reader->read(t,stopping,deck);if(value.observation&&value.observation->metadata)manual[deck-1]=true;}
 if(read.issue==rb::ReadIssue::Unavailable&&samples%20==0)reader=std::make_unique<rb::MemoryReader>(memory,connection.module,connection.version);
 std::this_thread::sleep_for(std::chrono::milliseconds(100));}
 bool anyAuto=false,anyManual=false;for(unsigned i=0;i<4;++i){report<<"Deck"<<i+1<<".ManualMetadata="<<manual[i]<<"\nDeck"<<i+1<<".AutomaticMetadata="<<automatic[i]<<'\n';anyAuto=anyAuto||automatic[i];anyManual=anyManual||manual[i];}
 for(const auto &entry:issues)report<<"Reader."<<entry.first<<"="<<entry.second<<'\n';report<<"Reader.Samples="<<samples<<"\nReader.Waiting="<<waiting<<"\nReader.ObservationsWithoutMetadata="<<withoutMetadata<<"\nMemory.Reads="<<memory.reads<<"\nMemory.FailedReads="<<memory.failed<<"\nMemory.LastReadError="<<memory.lastError<<'\n';
 memory.report(report);
 result=anyAuto?"AUTOMATIC_READER_WORKS":anyManual?"METADATA_READABLE_NO_AUTOMATIC_PLAYING_DECK":issues["LAYOUT_UNAVAILABLE"]?"INTERFACE_LAYOUT_NOT_READABLE":issues["NONE"]?"NO_METADATA_OR_NO_MOVING_DECK":"DISCOVERY_INCOMPLETE";
 }
 report<<"Result="<<result<<"\nInterpretation=Nearby numeric candidates are diagnostic observations, not verified playback fields. ReadAccessError=5 confirms access denied but does not identify the blocking software. ManualMetadata=1 with no AutomaticMetadata points to playback/master detection or a paused deck. No metadata alone does not prove a permissions block.\n";
 file<<report.str();file.close();std::cout<<report.str();std::wcout<<L"\nInforme / Report: "<<output.wstring()<<L"\n";
 if(!noPause){std::cout<<"Press Enter to close / Pulsa Intro para cerrar.\n";std::cin.get();}return 0;
 }catch(const std::exception &e){std::cerr<<"Diagnostic failed: "<<e.what()<<'\n';return 1;}
}
