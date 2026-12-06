// SPDX-License-Identifier: MIT
#include "../src/providers/library-artwork.hpp"
#include <filesystem>
#include <fstream>
#include <iostream>
#include <chrono>
namespace fs=std::filesystem;
using playing::core::ArtworkStatus;
namespace rb=playing::providers::rekordbox;
namespace detail=playing::providers::detail;
static unsigned checks=0;
static void check(bool ok,const char* message){++checks;if(!ok)throw std::runtime_error(message);}
static std::string bytes(const fs::path& p){std::ifstream f(p,std::ios::binary);return {std::istreambuf_iterator<char>(f),{}};}
int main(int argc,char** argv){try{
    check(argc==3,"DLL and isolated root required");
    const fs::path base=fs::u8path(argv[2]);check(base.is_absolute(),"Absolute isolated root");
    const auto root=base/("artwork-"+std::to_string(GetCurrentProcessId())+"-"+std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
    check(!fs::exists(root),"New fixture root");fs::create_directories(root);
    rb::Api api;api.load(argv[1]);rb::Connection writer(api);const auto database=root/"fixture.db";
    check(api.open(database.u8string().c_str(),&writer.db,6|0x10000,nullptr)==0,"Create isolated encrypted DB");
    const auto sql=[&](const std::string& value){check(api.exec(writer.db,value.c_str(),nullptr,nullptr,nullptr)==0,"Fixture SQL");};
    sql(rb::keySql);sql("PRAGMA journal_mode=WAL;CREATE TABLE djmdContent(ID TEXT,Title TEXT,ArtistID TEXT,ImagePath TEXT,rb_local_deleted INT);CREATE TABLE djmdArtist(ID TEXT,Name TEXT);INSERT INTO djmdArtist VALUES('a','Artist'),('b','Other');");
    const auto a=root/fs::u8path(u8"portada-á.bin"),b=root/"b.bin",c=root/"c.bin";
    {std::ofstream f(a,std::ios::binary);f<<"exact common artwork\0payload";}fs::copy_file(a,b);{std::ofstream f(c,std::ios::binary);f<<"different artwork!!!";}
    const auto row=[&](const char* id,const std::string& path,const char* artist="a",int deleted=0){sql("INSERT INTO djmdContent VALUES("+detail::quote(id)+",'Duplicate',"+detail::quote(artist)+","+detail::quote(path)+","+std::to_string(deleted)+")");};
    const auto clear=[&]{sql("DELETE FROM djmdContent");};
    const auto resolve=[&](ArtworkStatus expected,const std::string& id=std::string{}){
        const auto before=bytes(database),walBefore=bytes(fs::path(database.wstring()+L"-wal"));
        detail::RekordboxCover cover(argv[1]);playing::core::TrackState track{"Duplicate","Artist"};
        cover.enrich(track,database.u8string(),id);check(track.artwork.status==expected,"Artwork status");
        check((expected==ArtworkStatus::Ready)==bool(track.artwork.image),"No image on failure/missing");
        check(bytes(database)==before&&bytes(fs::path(database.wstring()+L"-wal"))==walBefore,"Lookup modified database or WAL");
        auto second=track;cover.enrich(second,database.u8string(),id);check(second.artwork==track.artwork,"Cached result differs");return track;
    };
    resolve(ArtworkStatus::Unknown);
    row("1",a.u8string());resolve(ArtworkStatus::Ready);
    row("2",b.u8string());const auto identical=resolve(ArtworkStatus::Ready);
    check(bytes(fs::u8path(identical.artwork.image->location))==bytes(a),"Selected common artwork bytes");
    row("3",c.u8string());const auto conflict=resolve(ArtworkStatus::Failed);
    // An explicit conflict must clear a previously enriched cover in the Core.
    playing::core::PlayingCore core;core.start();core.observe({playing::core::Playback::Playing,identical});core.observe({playing::core::Playback::Playing,conflict});
    check(core.snapshot()->track&&core.snapshot()->track->artwork.status==ArtworkStatus::Failed&&!core.snapshot()->track->artwork.image,"Conflict retained stale artwork");
    const auto exactId=resolve(ArtworkStatus::Ready,"1");check(fs::u8path(exactId.artwork.image->location)==a,"Authoritative content ID ignored");
    clear();row("1",a.u8string());row("2",c.u8string(),"b");resolve(ArtworkStatus::Ready);
    clear();row("1",a.u8string());row("2",c.u8string(),"a",1);resolve(ArtworkStatus::Ready);
    clear();row("1",a.u8string());row("2",a.u8string());resolve(ArtworkStatus::Ready);
    clear();row("1",a.u8string());row("2","");resolve(ArtworkStatus::Failed);
    clear();row("1","");row("2","");resolve(ArtworkStatus::Missing);
    clear();row("1","");resolve(ArtworkStatus::Missing);
    clear();row("1","not-found.jpg");resolve(ArtworkStatus::Missing);
    clear();row("1",a.u8string());row("2","not-found.jpg");resolve(ArtworkStatus::Failed);
    clear();for(int i=0;i<16;++i)row(std::to_string(i).c_str(),a.u8string());resolve(ArtworkStatus::Ready);
    row("17",a.u8string());resolve(ArtworkStatus::Failed);
    clear();row("1",a.u8string());row("2",c.u8string());fs::resize_file(c,fs::file_size(a));resolve(ArtworkStatus::Failed); // Same size, different bytes.
    clear();const auto shared=root/"share/PIONEER/Artwork/test/artwork.jpg";fs::create_directories(shared.parent_path());fs::copy_file(a,shared);
    row("1","/PIONEER/Artwork/test/artwork.jpg");row("2",b.u8string());resolve(ArtworkStatus::Ready);
    clear();row("1",a.filename().u8string());row("2",b.filename().u8string());resolve(ArtworkStatus::Ready);
    clear();sql("INSERT INTO djmdContent VALUES('q1','Love''s Theme','a',"+detail::quote(a.u8string())+",0),('q2','Love''s Theme','a',"+detail::quote(b.u8string())+",0)");
    {detail::RekordboxCover cover(argv[1]);playing::core::TrackState track{"Love's Theme","Artist"};cover.enrich(track,database.u8string());check(track.artwork.status==ArtworkStatus::Ready,"Quoted title duplicate lookup");}
    clear();const auto largeA=root/"large-a.bin",largeB=root/"large-b.bin";
    {std::ofstream f(largeA,std::ios::binary);f<<"x";}fs::resize_file(largeA,9*1024*1024);fs::copy_file(largeA,largeB);
    row("1",largeA.u8string());resolve(ArtworkStatus::Ready); // Unique-row path remains stat-only.
    row("2",largeB.u8string());resolve(ArtworkStatus::Failed); // Bounded duplicate comparison.
    clear();fs::resize_file(largeA,8*1024*1024);fs::resize_file(largeB,8*1024*1024);
    const auto largeC=root/"large-c.bin",largeD=root/"large-d.bin";fs::create_hard_link(largeA,largeC);fs::create_hard_link(largeA,largeD);
    row("1",largeA.u8string());row("2",largeB.u8string());row("3",largeC.u8string());row("4",largeD.u8string());resolve(ArtworkStatus::Failed); // Total comparison budget, not just per-image size.
    std::cout<<"PASS "<<checks<<" duplicate-artwork checks; encrypted fixture read-only; exact consensus and conflict rejection\n";return 0;
}catch(const std::exception& e){std::cerr<<e.what()<<'\n';return 1;}}
