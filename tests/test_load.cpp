// SPDX-FileCopyrightText: 2026 Jan Kleinert <jan.kleinert@dlr.de>
//
// SPDX-License-Identifier: MPL-2.0

// Loads geoml_plugin through its build-tree manifest (grunk::plugin::load_manifest)
// and confirms it's reported as loaded, and that its "geoml" namespace table is
// visible to plain Lua - same shape as grunk-occt's own identical test_load.cpp.
// GEOML_PLUGIN_MANIFEST is set by CMakeLists.txt to the geoml.yml written by
// grunk_add_plugin_manifest.

#include <grunk/dynamic.hpp>
#include <grunk/plugin.hpp>

#include <gtest/gtest.h>

TEST(Load, PluginLoadsAndReportsItself)
{
    grunk::state state;

#if defined(GRUNK_GEOML_WITH_ADOLC)
    // The AD build's geoml.yml depends on adolc (see ../CMakeLists.txt); load it from
    // its own manifest first, so load_manifest below needn't find it by name.
    grunk::plugin::load_manifest(state, ADOLC_PLUGIN_MANIFEST);
#endif
    grunk::PluginInfo info = grunk::plugin::load_manifest(state, GEOML_PLUGIN_MANIFEST);

    EXPECT_EQ(info.name, "geoml");

    ASSERT_FALSE(state.plugins().empty());
    EXPECT_EQ(state.plugins().back().name, "geoml");

    // create_env()'s environment falls back to grunk's *registered-symbol* table
    // (original_env), not to Lua's base library - see grunk-occt's own identical
    // test_load.cpp comment. Check the namespace table directly via the
    // environment's own indexing instead of evaluating a Lua script.
    auto env = state.create_env();
    sol::object geoml_ns = env["geoml"];
    EXPECT_EQ(geoml_ns.get_type(), sol::type::table);
}
