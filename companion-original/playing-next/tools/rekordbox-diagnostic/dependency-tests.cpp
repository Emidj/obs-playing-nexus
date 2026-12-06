// SPDX-License-Identifier: MIT
#include "playing/providers/rekordbox-live.hpp"
#include "rekordbox-memory-fixture.hpp"
#include <iostream>
using namespace playing::providers::rekordbox;
Read result(MemoryReader &reader,unsigned manual){const std::atomic<bool> stop{false};for(unsigned i=0;i<1000;++i){auto r=reader.read(1,stop,manual);if(r.issue!=ReadIssue::Searching)return r;}throw std::runtime_error("Discovery timeout");}
struct Denied final:playing::providers::virtualdj::Memory{bool read(std::uint64_t,void *,std::size_t)override{return false;}};
int main(){unsigned checks=0;auto check=[&](bool ok,const char *why){if(!ok)throw std::runtime_error(why);++checks;std::cout<<"PASS "<<why<<'\n';};try{
 const std::string version="7.2.19.0";
 check(parseLabels("Titolo: Song\nArtista: Name\nAlbum: Album").has_value(),"Italian label names with supported separators are accepted");
 check(!parseLabels(u8"Title： Song\nArtist： Name\nAlbum： Album"),"Full-width separators are unsupported by the current production parser");
 check(!parseLabels("Title: Song\nArtist: Name"),"Two-line label text is unsupported by the current production parser");
 {RekordboxFixture f;MemoryReader r(f,f.base(),version);check(result(r,1).observation->metadata.has_value(),"Baseline manual metadata available with the same version");}
 {RekordboxFixture f;f.text(f.texts[0],"");MemoryReader r(f,f.base(),version);auto value=result(r,1);check(value.observation&&!value.observation->metadata,"Empty UI labels produce no title despite valid deck structure");}
 {RekordboxFixture f;f.put<std::uint64_t>(0x130000+0x370+2*8,0);MemoryReader r(f,f.base(),version);check(result(r,1).issue==ReadIssue::Unavailable,"Missing fourth-view structure prevents reading otherwise populated deck");}
 {RekordboxFixture f;f.text(0x1f0000+4*0x1000,"HIDDEN");MemoryReader r(f,f.base(),version);check(result(r,1).observation->metadata.has_value(),"Manual metadata remains readable with another deck MASTER control missing");check(result(r,0).issue==ReadIssue::Unavailable,"Automatic selection rejects missing MASTER control on another deck");}
 {RekordboxFixture f;Denied d;MemoryReader r(d,f.base(),version);check(result(r,1).issue==ReadIssue::Unavailable,"Read denial is distinct from a good-reader baseline in controlled memory");}
 std::cout<<checks<<" controlled dependency checks; fixtures only, not live Rekordbox settings\n";return 0;
 }catch(const std::exception &e){std::cerr<<"FAIL "<<e.what()<<'\n';return 1;}}
