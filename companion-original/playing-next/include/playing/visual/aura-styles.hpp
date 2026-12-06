// SPDX-License-Identifier: MIT
#pragma once
#include <array>
#include <QRect>
#include <QRectF>
namespace playing::visual {
struct AuraStyle {const char *id,*name;QRect crop;QRectF ornament;const char *rim;};
// Ordered persisted selections 25..34 / internal styles 23..32. Never reorder.
inline const std::array<AuraStyle,10>& auraStyles(){static const std::array<AuraStyle,10> styles{{
    {"crystal-bloom","Crystal Bloom",QRect(148,143,1046,747),QRectF(0,2.00000000000001,162.431057563588,116),"#AC5EE9"},
    {"liquid-harmony","Liquid Harmony",QRect(62,165,1231,712),QRectF(0,11.4151096669374,168,97.1697806661251),"#53C8E7"},
    {"nexus-flow","Nexus Flow",QRect(91,225,1097,559),QRectF(0,17.1959890610757,168,85.6080218778487),"#DCA343"},
    {"organic-motion","Organic Motion",QRect(60,162,1150,789),QRectF(0,2.36869565217391,168,115.262608695652),"#58A46C"},
    {"cloudscape","Cloudscape",QRect(34,266,1273,572),QRectF(0,22.2560879811469,168,75.4878240377062),"#B590EC"},
    {"sunset-groove","Sunset Groove",QRect(86,184,913,653),QRectF(0,19.8017524644031,118,84.3964950711939),"#E89B4A"},
    {"artistic-pulse","Artistic Pulse",QRect(64,184,1126,693),QRectF(0,8.30195381882771,168,103.396092362345),"#E754B9"},
    {"sakura-dreams","Sakura Dreams",QRect(24,201,1051,685),QRectF(0,5.25214081826831,168,109.495718363463),"#E890B0"},
    {"prism-waves","Prism Waves",QRect(79,267,844,560),QRectF(0,4.2654028436019,168,111.469194312796),"#AE9BDF"},
    {"infinite-motion","Infinite Motion",QRect(134,267,940,507),QRectF(0,14.6936170212766,168,90.6127659574468),"#678FF5"}
}};return styles;}
}
