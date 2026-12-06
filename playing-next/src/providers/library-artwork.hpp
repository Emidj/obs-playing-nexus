// SPDX-License-Identifier: MIT
#pragma once
#include "rekordbox-database.hpp"
#include "playing/providers/rekordbox-history.hpp"
#include "playing/core/playing-core.hpp"
#include <chrono>
#include <fstream>
#include <algorithm>
#include <vector>
#include <array>
namespace playing::providers::detail {
inline std::filesystem::path environment(const wchar_t *name){std::wstring value(32768,L'\0');const auto n=GetEnvironmentVariableW(name,value.data(),static_cast<DWORD>(value.size()));if(!n||n>=value.size())return {};value.resize(n);return value;}
inline std::string quote(const std::string &value){std::string result="'";for(char c:value){result+=c;if(c=='\'')result+='\'';}return result+"'";}
// Worker-only read-only lookup. Ambiguous metadata never chooses an arbitrary cover.
class RekordboxCover {
    std::string library_,last_;core::Artwork cached_;
    std::chrono::steady_clock::time_point next_{};
    static int timeout(void *p){return std::chrono::steady_clock::now()>*static_cast<std::chrono::steady_clock::time_point*>(p);}
    struct FileStamp {
        std::filesystem::path path;
        std::uintmax_t size;
        std::filesystem::file_time_type modified;
        bool unchanged() const {
            return std::filesystem::is_regular_file(path)&&std::filesystem::file_size(path)==size
                &&std::filesystem::last_write_time(path)==modified;
        }
    };
    static std::filesystem::path resolve(const std::filesystem::path &database,const std::string &image){
        if(image.rfind("/PIONEER/Artwork/",0)==0)return database.parent_path()/L"share"/std::filesystem::u8path(image.substr(1));
        auto path=std::filesystem::u8path(image);return path.is_absolute()?path:database.parent_path()/path;
    }
    // Duplicate rows are safe only if every candidate supplies the same bytes.
    // Bound disk work on the provider worker; never read image data for a unique row.
    static bool equivalent(const std::vector<FileStamp> &files,std::chrono::steady_clock::time_point deadline){
        constexpr std::uintmax_t maxImage=8*1024*1024;
        std::uintmax_t remaining=32*1024*1024;
        std::array<char,16384> first{},other{};
        for(std::size_t i=1;i<files.size();++i){
            if(std::chrono::steady_clock::now()>deadline)return false;
            if(files[i].path.lexically_normal()==files[0].path.lexically_normal())continue;
            if(!files[0].size||files[0].size>maxImage||files[i].size!=files[0].size||files[0].size>remaining/2)return false;
            std::ifstream a(files[0].path,std::ios::binary),b(files[i].path,std::ios::binary);
            if(!a||!b)return false;
            std::uintmax_t left=files[0].size;
            while(left){
                if(std::chrono::steady_clock::now()>deadline)return false;
                const auto count=static_cast<std::streamsize>(std::min<std::uintmax_t>(left,first.size()));
                a.read(first.data(),count);b.read(other.data(),count);
                if(a.gcount()!=count||b.gcount()!=count||!std::equal(first.begin(),first.begin()+count,other.begin()))return false;
                left-=static_cast<std::uintmax_t>(count);remaining-=static_cast<std::uintmax_t>(count)*2;
            }
        }
        if(std::chrono::steady_clock::now()>deadline)return false;
        return std::all_of(files.begin(),files.end(),[](const FileStamp &file){return file.unchanged();});
    }
public:
    explicit RekordboxCover(std::string library={}):library_(std::move(library)){}
    void enrich(core::TrackState &track,const std::string &database={},const std::string &contentId={}){
        if(library_.empty())return;
        const auto key=database+'\n'+contentId+'\n'+track.title+'\n'+track.artist;
        if(key==last_&&std::chrono::steady_clock::now()<next_){track.artwork=cached_;return;}
        last_=key;next_=std::chrono::steady_clock::now()+std::chrono::seconds(1);cached_={};track.artwork={};
        bool duplicate=false;
        const auto rejectAmbiguous=[&]{cached_={core::ArtworkStatus::Failed,{}};track.artwork=cached_;};
        try{auto paths=std::vector<std::filesystem::path>{};if(!database.empty())paths.push_back(std::filesystem::u8path(database));else if(const auto path=discoverRekordboxDatabase())paths.push_back(std::filesystem::u8path(*path));
            if(paths.size()!=1)return;const auto path=paths.front();rekordbox::Api api;api.load(library_);rekordbox::Connection connection(api);
            if(api.open(path.u8string().c_str(),&connection.db,0x10001,nullptr)!=0||api.readonly(connection.db,"main")!=1)return;
            auto deadline=std::chrono::steady_clock::now()+std::chrono::milliseconds(250);api.progress(connection.db,1000,timeout,&deadline);api.timeout(connection.db,25);api.limit(connection.db,0,1024*1024);
            if(api.exec(connection.db,rekordbox::keySql,nullptr,nullptr,nullptr)!=0)return;
            if(api.exec(connection.db,"PRAGMA query_only=ON;PRAGMA trusted_schema=OFF",nullptr,nullptr,nullptr)!=0)return;
            const auto condition=contentId.empty()?"c.Title="+quote(track.title)+" AND COALESCE(a.Name,'')="+quote(track.artist):"c.ID="+quote(contentId);
            const auto sql="SELECT c.ImagePath FROM djmdContent c LEFT JOIN djmdArtist a ON a.ID=c.ArtistID WHERE COALESCE(c.rb_local_deleted,0)=0 AND "+condition+" LIMIT 17";
            rekordbox::Statement stmt(api);if(api.prepare(connection.db,sql.c_str(),-1,&stmt.value,nullptr)!=0)return;
            std::vector<std::string> images;int step=0;
            while((step=api.step(stmt.value))==100){
                if(images.size()==16){rejectAmbiguous();return;} // No consensus from a truncated result.
                const auto raw=api.text(stmt.value,0);const int size=api.bytes(stmt.value,0);
                if(size<0||size>4096)return;
                images.emplace_back(raw?std::string(reinterpret_cast<const char*>(raw),static_cast<std::size_t>(size)):"");
                if(images.back().find('\0')!=std::string::npos)return;
            }
            if(step!=101||images.empty())return;
            duplicate=images.size()>1;
            if(std::all_of(images.begin(),images.end(),[](const std::string &image){return image.empty();})){
                cached_={core::ArtworkStatus::Missing,{}};track.artwork=cached_;return;
            }
            if(std::any_of(images.begin(),images.end(),[](const std::string &image){return image.empty();})){rejectAmbiguous();return;}
            const auto resolved=resolve(path,images.front());
            if(images.size()>1){
                std::vector<FileStamp> files;
                for(const auto &image:images){
                    auto file=resolve(path,image);
                    if(!std::filesystem::is_regular_file(file)){rejectAmbiguous();return;}
                    files.push_back({file,std::filesystem::file_size(file),std::filesystem::last_write_time(file)});
                }
                if(!equivalent(files,deadline)){rejectAmbiguous();return;}
            }
            if(std::filesystem::is_regular_file(resolved)){cached_={core::ArtworkStatus::Ready,core::ImageReference{core::ImageKind::LocalFile,resolved.u8string(),std::to_string(std::filesystem::last_write_time(resolved).time_since_epoch().count())}};next_=std::chrono::steady_clock::now()+std::chrono::seconds(10);}
            else cached_={core::ArtworkStatus::Missing,{}};
            track.artwork=cached_;
        }catch(...){if(duplicate)rejectAmbiguous();else track.artwork={};}
    }
};
} // namespace playing::providers::detail
