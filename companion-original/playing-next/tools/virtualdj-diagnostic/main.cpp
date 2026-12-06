// SPDX-License-Identifier: MIT
// Manual, read-only live check. Not an automated test or an installed component.
#include "playing/providers/virtualdj-live.hpp"
#include <chrono>
#include <iostream>
#include <stdexcept>
#include <thread>

namespace {
std::string json(const std::string &text) {
    std::string out = "\"";
    for (unsigned char ch : text) {
        if (ch == '"' || ch == '\\') out += '\\';
        if (ch < 32) { out += '?'; continue; }
        out += static_cast<char>(ch);
    }
    return out + '"';
}
}
int main(int argc, char **argv) {
    using namespace playing::providers;
    try {
        const int seconds = argc > 1 ? std::stoi(argv[1]) : 5;
        if (seconds < 1 || seconds > 180) throw std::invalid_argument("Duration must be 1..180 seconds");
        auto connection = virtualdj::discover();
        std::cout << "{\"version\":" << json(connection.version)
                  << ",\"processIssue\":" << static_cast<int>(connection.issue) << "}" << std::endl;
        if (connection.issue != virtualdj::ProcessIssue::None || !connection.memory) return 2;
        const auto decoded = virtualdj::decode(*connection.memory, connection.module, connection.version);
        std::cout << "{\"decodeIssue\":" << static_cast<int>(decoded.issue)
                  << ",\"decks\":" << decoded.frame.count << "}" << std::endl;
        if (decoded.issue != virtualdj::SelectionIssue::None) return 3;
        for (unsigned i = 0; i < decoded.frame.count; ++i) {
            const auto &deck = decoded.frame.decks[i];
            std::cout << "{\"deck\":" << i + 1 << ",\"playing\":" << (deck.playing ? "true" : "false")
                      << ",\"master\":" << (deck.address == decoded.frame.master ? "true" : "false");
            if (deck.track) std::cout << ",\"title\":" << json(deck.track->title) << ",\"artist\":" << json(deck.track->artist);
            std::cout << "}" << std::endl;
        }
        connection.memory.reset();
        VirtualDjLive provider(Request{"virtualdj"}); provider.start();
        const auto start = std::chrono::steady_clock::now(); bool sawPlaying = false; std::string previous;
        unsigned observations = 0;
        while (std::chrono::steady_clock::now() - start < std::chrono::seconds(seconds)) {
            const auto sample = provider.sample();
            if (sample.kind != SampleKind::Pending) {
                std::string row = "{\"sample\":" + std::to_string(static_cast<int>(sample.kind))
                    + ",\"issue\":" + std::to_string(static_cast<int>(sample.issue));
                if (sample.observation) {
                    ++observations; row += ",\"playback\":" + std::to_string(static_cast<int>(sample.observation->playback));
                    if (sample.observation->metadata) {
                        const auto &track = *sample.observation->metadata;
                        sawPlaying = sawPlaying || sample.observation->playback == playing::core::Playback::Playing;
                        row += ",\"title\":" + json(track.title) + ",\"artist\":" + json(track.artist)
                            + ",\"artworkStatus\":" + std::to_string(static_cast<int>(track.artwork.status));
                        if (track.artwork.image) row += ",\"artwork\":" + json(track.artwork.image->location);
                    }
                }
                row += "}";
                if (row != previous) { std::cout << row << std::endl; previous = row; }
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(100));
        }
        provider.stop();
        std::cout << "{\"observations\":" << observations << ",\"sawPlaying\":" << (sawPlaying ? "true" : "false") << "}" << std::endl;
        return sawPlaying ? 0 : 4;
    } catch (const std::exception &error) { std::cerr << error.what() << '\n'; return 1; }
}
