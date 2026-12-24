# SPDX-FileCopyrightText: 2026 Jan Kleinert <jan.kleinert@dlr.de>
#
# SPDX-License-Identifier: MPL-2.0

# Clones, builds, and installs grunk into .deps/grunk (or .deps/<GRUNK_INSTALL_NAME>,
# see below) - run via `cmake -P scripts/install_grunk.cmake` (see pixi.toml's own
# install_grunk task). Copied verbatim from grunk-occt/scripts/install_grunk.cmake -
# same dependency, same pinning mechanism, same rationale (see that file's own,
# longer comment for the full "shared libraries, not vendored" story this plugin
# inherits unchanged).
#
# GRUNK_REV was bumped 2026-09-28 past grunk-occt's own current pin
# (583da89f0184ef6333000c45573da65a9dd551d0), to
# c0cc16d83437811b0868ea78a04dbeafeaa0f57e - lands two real, generic grunk fixes,
# both previously carried as this plugin's own local workarounds:
#   - Param.kind()'s over-broad canonical-spelling rejection breaking
#     std::string/std::vector<T> (see DESIGN.md's "Handle(X) cross-plugin
#     sharing"/two-bugs-fixed-upstream entries) - landed in an earlier bump to
#     b836a656f97765f0b48f7a527cf977454a830873.
#   - DynamicFeature never registered sol::meta_function::call, so calling a
#     Feature-wrapped value as obj(...) (e.g. geoml.Transform's own operator())
#     failed inside a real recipe's decorated/parametric environment with
#     "attempt to call a sol.grunk::Feature<...> value", even though the exact
#     same call worked fine in a plain, undecorated script (see this repo's own
#     src/transform_extras.hpp, whose "apply" method workaround this bump lets
#     Step 4 of the plan remove). Fixed generically (the same
#     make_dynamic_action pattern already used for +/-/*// etc.), not
#     Transform-specific - any Feature-wrapped type with its own bound
#     operator() now works the same way. Landed in c0cc16d, with a new
#     permanent grunk test (operators.usertype_call_lua).
# Bumped again 2026-09-29, past grunk-occt's own now-matching pin, to
# d9b079905d4eccaa08d51265ab2f6ef6b76786cd - lands grunk.codegen's new
# sol_base_classes.hpp generation (SOL_BASE_CLASSES/SOL_DERIVED_CLASSES,
# aggregated across a whole run), the missing piece (alongside this plugin's
# own src/geoml_sol_traits.hpp rebind_actual_type member and codegen/hooks.py's
# by-value emit_param() override, both already in place) that lets sol2's own
# Handle(Derived)->Handle(Base) unique-usertype conversion work generically,
# once this plugin's own bindings are regenerated - see DESIGN.md's "The real
# root cause, fixed upstream" entry, and grunk-occt/DESIGN.md's own longer
# writeup for the full three-part mechanism. grunk-occt's own pin now matches
# (bumped to the same commit) - the two plugins build against the same grunk
# revision again.
# Bumped again 2026-09-29, to 13ab6232fdcd7b7e20a916392cfbb607417fb143 - lands
# a fix to with_std_vector()'s own cast_to_element (was taking its element by
# reference, which sol2's base-aware unique-usertype checker excludes from any
# Derived->Base conversion attempt at all - the same reference-exclusion this
# project already worked around for plain Handle(X) parameters). This is what
# lets src/curve_vec_extras.hpp's hand-written escape hatch be replaced by the
# native occt.Geom_Curve.as_vec(...) - see DESIGN.md.
# Bumped again 2026-09-29, to 40d8a1ebd9f020ba3481b9949437d2aafe95425a - lands a
# real usability fix, not a bug: a mutating member function (non-const `self`,
# void return - e.g. occt.gp_GTrsf:SetValue) called through the decorated/
# parametric environment now throws immediately with a clear message instead of
# silently doing nothing (grunk's own evaluation is lazy/pull-based - the
# call's own result feature, if never read, was simply never evaluated, so the
# real C++ mutation never ran at all). This is the exact bug that made
# wing_loft.grr.yml's own first attempt at building its 3 gp_GTrsf transforms
# (bare, separate SetValue(...) statements, no modules:) silently produce 3
# untransformed/identical curves - see this repo's own DESIGN.md's
# "load_carrier/wing_loft: real line-by-line re-port" for the full story.
# Bumped again 2026-09-30, to 2742afb12c65efc0e6587c2198609e6463ddea4b - lands a
# new generate.REJECTED sentinel, distinct from None, that classify_param() can
# return to mean "positively recognized and rejected" rather than "not my
# concern, use the fallback" - fixes the real ambiguity that let an
# NCollection_Array1/2 parameter this plugin's own hooks.py meant to reject (a
# mutable reference specifically - the unsupported-element case is a deliberate
# divergence from grunk-occt's own copy, see this repo's own DESIGN.md) silently
# fall through to being accepted as a plain "object" instead.
# Bumped again 2026-09-30, to 1566d7459acfbc42db74b43517267143bf48d438 - lands a fix to DynamicFeature::as():
# its returned proxy used to capture `this` (a raw pointer to the DynamicFeature
# it was called on) instead of a copy, so calling :as(Type) on the unnamed
# result of a module-function call (no other Lua reference keeps that temporary
# alive) could leave the captured pointer dangling once Lua's GC collected it -
# found the hard way in this repo's own airplane_seats.grr.yml (a real,
# reproducible segfault inside geoml::Shape::shape()), which had worked around
# it by avoiding :as() entirely (module helpers returning a plain TopoDS_Shape
# instead of a geoml::Shape). See this repo's own DESIGN.md for the full story.
# Turned out this alone wasn't enough - reverting the workaround with only this
# fix pinned still segfaulted, from a second, separate bug (see the next bump).
# Bumped again 2026-11-05, to ba3b775d89509d1f94e41c27092919561c247304 (grunk's
# own main, post PR grunk-dev/grunk#299 merge) - lands SOL_ALL_SAFETIES_ON=1 as
# an INTERFACE compile definition on grunk::dynamic: sol2 now does *checked*
# argument/userdata extraction everywhere instead of defaulting to unchecked -
# this was the real, second bug behind the segfault above (a geoml::Shape
# value passed directly where a TopoDS_Shape was expected got silently
# reinterpreted instead of rejected; has nothing to do with :as() specifically,
# confirmed via a recipe-free, :as()-free minimal repro). The mismatch now
# throws a clear, catchable sol::error instead of crashing - the :as()
# workaround in this repo's own airplane_seats.grr.yml can finally be removed
# for real, now that this is actually pinned (see DESIGN.md's own follow-up
# entry for the full story, including the one grunk-occt-side regression this
# flag caused and how it was fixed there).
#
# Bumped again 2026-11-13 to 6bf642412c7d501101585a41370050386551f759 (grunk's
# own main, post PR grunk-dev/grunk#315 merge) - lands generate.py's
# emit_callable() always wrapping in sol::overload(...), even for a single
# discovered C++ overload: a CodeGenerator subclass's own emit_callable() can
# legally splice multiple comma-separated candidate lambdas into what the
# generator still counts as one logical overload - exactly what this repo's own
# codegen/hooks.py TopoDS_Shape-widening emit_callable does (one candidate per
# concrete subtype). Without the unconditional wrap, that widening spliced
# extra literal positional arguments directly into register_function()/
# add_member_function(), both of which take exactly one Func parameter: a hard
# compile error, not a silent bug. Pure python/grunk/codegen/generate.py
# change - no effect on already-generated generated/*.cpp or the runtime C++
# libraries, only on the next `generate_code` run. grunk-occt's own pin bumped
# to the same commit.
#
# Bumped again 2026-11-17 to 6b08b0e0dec3d66b56a2e7eaa415ebdd67b7a9dc (grunk's
# own main, post PR grunk-dev/grunk#317 merge, fixing grunk-dev/grunk#300) -
# with_std_vector()'s element cast is now a named function template instead of
# a lambda. Under Clang, sol2's __PRETTY_FUNCTION__-derived metatable name for
# that lambda was identical across instantiations, so Handle(Geom_Curve)'s
# as_vec silently reused gp_Pnt's cast and rejected every argument - the
# macOS-only occt.Geom_Curve.as_vec failure. Runtime header change: requires
# a rebuild, not just a regenerate. grunk-occt's own pin bumped to the same
# commit.
# Bumped 2026-12-24 to v0.6.1, grunk-occt's current pin (plugin manifests,
# loading by name, ABI fingerprint; 0.6.1 fixes modify_type under `uses:`
# autoload, grunk-dev/grunk#326). Must equal pixi.toml's grunk pins: grunk refuses
# a plugin whose ABI fingerprint differs from its own.
#
# Optional -D GRUNK_INSTALL_NAME=<name>: an alternate install-directory name under
# .deps/ (e.g. "grunk-ad" for [feature.ad.tasks]'s own invocation) - defaults to
# "grunk", same convention as grunk-occt.

cmake_minimum_required(VERSION 3.15)

if(NOT DEFINED GRUNK_INSTALL_NAME)
    set(GRUNK_INSTALL_NAME "grunk")
endif()
set(GRUNK_REV "2e244fdd087508e97ac059c70121b91a62d86958") # v0.6.1

get_filename_component(PROJECT_ROOT "${CMAKE_CURRENT_LIST_DIR}/.." ABSOLUTE)
set(GRUNK_PREFIX "${PROJECT_ROOT}/.deps/${GRUNK_INSTALL_NAME}")
set(GRUNK_CHECKOUT "${PROJECT_ROOT}/build/_deps/${GRUNK_INSTALL_NAME}")

# The stamp records which GRUNK_REV the prefix was built from, so bumping the pin
# rebuilds grunk instead of silently keeping an older install (same as
# grunk-occt's copy of this script).
set(GRUNK_STAMP "${GRUNK_PREFIX}/grunk_rev.txt")
if(EXISTS "${GRUNK_STAMP}")
    file(READ "${GRUNK_STAMP}" _installed_rev)
    string(STRIP "${_installed_rev}" _installed_rev)
    if(_installed_rev STREQUAL GRUNK_REV)
        message(STATUS "grunk ${GRUNK_REV} already installed at ${GRUNK_PREFIX} - skipping (delete this directory to force a rebuild).")
        return()
    endif()
endif()
if(EXISTS "${GRUNK_PREFIX}")
    message(STATUS "Removing ${GRUNK_PREFIX} (built from a different grunk revision)")
    file(REMOVE_RECURSE "${GRUNK_PREFIX}")
endif()

function(run_or_die)
    execute_process(${ARGV} RESULT_VARIABLE _result)
    if(NOT _result EQUAL 0)
        message(FATAL_ERROR "Command failed (exit ${_result}): ${ARGV}")
    endif()
endfunction()

if(NOT EXISTS "${GRUNK_CHECKOUT}/.git")
    file(MAKE_DIRECTORY "${PROJECT_ROOT}/build/_deps")
    run_or_die(COMMAND git clone https://github.com/grunk-dev/grunk.git "${GRUNK_INSTALL_NAME}"
        WORKING_DIRECTORY "${PROJECT_ROOT}/build/_deps")
endif()

run_or_die(COMMAND git fetch origin "${GRUNK_REV}" WORKING_DIRECTORY "${GRUNK_CHECKOUT}")
run_or_die(COMMAND git checkout "${GRUNK_REV}" WORKING_DIRECTORY "${GRUNK_CHECKOUT}")

run_or_die(COMMAND "${CMAKE_COMMAND}" -G Ninja -S . -B build
        -D CMAKE_BUILD_TYPE=Release
        -D CMAKE_INSTALL_PREFIX=${GRUNK_PREFIX}
        -D GRUNK_WITH_TASKFLOW=OFF
        -D GRUNK_WITH_DYNAMIC=ON
        -D GRUNK_WITH_RECIPE=ON
        -D GRUNK_WITH_PLUGIN=ON
        -D GRUNK_TESTS=OFF
        -D GRUNK_PYTHON=OFF
    WORKING_DIRECTORY "${GRUNK_CHECKOUT}")
run_or_die(COMMAND "${CMAKE_COMMAND}" --build build --parallel WORKING_DIRECTORY "${GRUNK_CHECKOUT}")
run_or_die(COMMAND "${CMAKE_COMMAND}" --install build WORKING_DIRECTORY "${GRUNK_CHECKOUT}")

file(WRITE "${GRUNK_STAMP}" "${GRUNK_REV}\n")
message(STATUS "grunk installed to ${GRUNK_PREFIX}")
