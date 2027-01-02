#!/usr/bin/env python3
"""Deterministically generate and verify KnitCraft.xcodeproj and its shared xcscheme."""

from __future__ import annotations

import hashlib
import os
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Dict, List, Set, Tuple

ROOT = Path(__file__).resolve().parent.parent
PROJECT_NAME = "KnitCraft"
TEST_TARGET_NAME = "KnitCraftTests"
APP_DIR = ROOT / PROJECT_NAME
TEST_DIR = ROOT / TEST_TARGET_NAME
XCODEPROJ_DIR = ROOT / f"{PROJECT_NAME}.xcodeproj"
PBXPROJ_PATH = XCODEPROJ_DIR / "project.pbxproj"
SCHEME_PATH = XCODEPROJ_DIR / "xcshareddata" / "xcschemes" / f"{PROJECT_NAME}.xcscheme"


def make_id(key: str) -> str:
    """Return a deterministic 24-character uppercase hex PBX UUID."""
    return hashlib.sha256(f"knitcraft::{key}".encode("utf-8")).hexdigest()[:24].upper()


def pbx_quote(value: str) -> str:
    """Quote a pbxproj scalar string when it contains non-identifier characters."""
    if re.fullmatch(r"[A-Za-z0-9_./$]+", value) and not value.startswith("$") and "/" not in value:
        return value
    escaped = value.replace("\\", "\\\\").replace('"', '\\"')
    return f'"{escaped}"'


def collect_swift_files(base_dir: Path) -> List[Path]:
    return sorted(p for p in base_dir.rglob("*.swift") if p.is_file())


def build_group_tree(base_dir: Path, files: List[Path], include_assets: bool = False) -> Tuple[str, Dict[str, dict]]:
    """Build PBXGroup and PBXFileReference definitions for a source directory tree."""
    groups: Dict[str, dict] = {}
    file_refs: Dict[str, dict] = {}

    def ensure_group(rel_dir: Path) -> str:
        rel_posix = rel_dir.as_posix()
        if rel_posix in groups:
            return groups[rel_posix]["id"]
        gid = make_id(f"group::{base_dir.name}/{rel_posix}")
        name = base_dir.name if rel_posix == "." else rel_dir.name
        groups[rel_posix] = {
            "id": gid,
            "path": name,
            "children": [],
            "comment": name,
        }
        if rel_posix != ".":
            parent_id = ensure_group(rel_dir.parent)
            parent_key = rel_dir.parent.as_posix()
            if gid not in [c[0] for c in groups[parent_key]["children"]]:
                groups[parent_key]["children"].append((gid, name))
        return gid

    root_id = ensure_group(Path("."))

    for fpath in files:
        rel = fpath.relative_to(base_dir)
        parent_gid = ensure_group(rel.parent)
        fid = make_id(f"fileref::{base_dir.name}/{rel.as_posix()}")
        file_refs[fpath.relative_to(ROOT).as_posix()] = {
            "id": fid,
            "name": fpath.name,
            "lastKnownFileType": "sourcecode.swift",
            "path": fpath.name,
            "rel_from_root": fpath.relative_to(ROOT).as_posix(),
        }
        groups[rel.parent.as_posix()]["children"].append((fid, fpath.name))

    if include_assets:
        assets_dir = base_dir / "Assets.xcassets"
        if assets_dir.is_dir():
            aid = make_id(f"fileref::{base_dir.name}/Assets.xcassets")
            file_refs[assets_dir.relative_to(ROOT).as_posix()] = {
                "id": aid,
                "name": "Assets.xcassets",
                "lastKnownFileType": "folder.assetcatalog",
                "path": "Assets.xcassets",
                "rel_from_root": assets_dir.relative_to(ROOT).as_posix(),
            }
            groups["."]["children"].append((aid, "Assets.xcassets"))

    return root_id, {"groups": groups, "file_refs": file_refs}


def generate() -> None:
    app_swift = collect_swift_files(APP_DIR)
    test_swift = collect_swift_files(TEST_DIR)
    if not app_swift:
        raise RuntimeError(f"No Swift files found under {APP_DIR}")
    if not test_swift:
        raise RuntimeError(f"No Swift files found under {TEST_DIR}")

    app_group_id, app_tree = build_group_tree(APP_DIR, app_swift, include_assets=True)
    test_group_id, test_tree = build_group_tree(TEST_DIR, test_swift, include_assets=False)

    # Shared JSON resources
    shared_group_id = make_id("group::shared")
    seed_json_ref_id = make_id("fileref::shared/seed-data.json")
    fixtures_json_ref_id = make_id("fileref::shared/contract-fixtures.json")
    seed_json_bf_id = make_id("buildfile::app::shared/seed-data.json")
    fixtures_json_bf_id = make_id("buildfile::test::shared/contract-fixtures.json")

    if not (ROOT / "shared" / "seed-data.json").is_file():
        raise RuntimeError("Missing shared/seed-data.json")
    if not (ROOT / "shared" / "contract-fixtures.json").is_file():
        raise RuntimeError("Missing shared/contract-fixtures.json")

    # Core object IDs
    project_id = make_id("project::root")
    main_group_id = make_id("group::main")
    products_group_id = make_id("group::products")

    app_product_ref_id = make_id("product::KnitCraft.app")
    test_product_ref_id = make_id("product::KnitCraftTests.xctest")

    app_target_id = make_id("target::KnitCraft")
    test_target_id = make_id("target::KnitCraftTests")

    app_sources_phase_id = make_id("phase::app_sources")
    app_frameworks_phase_id = make_id("phase::app_frameworks")
    app_resources_phase_id = make_id("phase::app_resources")

    test_sources_phase_id = make_id("phase::test_sources")
    test_frameworks_phase_id = make_id("phase::test_frameworks")
    test_resources_phase_id = make_id("phase::test_resources")

    container_proxy_id = make_id("proxy::test_depends_on_app")
    target_dep_id = make_id("dep::test_depends_on_app")

    proj_cfg_list_id = make_id("cfglist::project")
    proj_dbg_cfg_id = make_id("cfg::project_debug")
    proj_rel_cfg_id = make_id("cfg::project_release")

    app_cfg_list_id = make_id("cfglist::app")
    app_dbg_cfg_id = make_id("cfg::app_debug")
    app_rel_cfg_id = make_id("cfg::app_release")

    test_cfg_list_id = make_id("cfglist::test")
    test_dbg_cfg_id = make_id("cfg::test_debug")
    test_rel_cfg_id = make_id("cfg::test_release")

    # Build files
    build_files: List[dict] = []
    app_source_bf_ids: List[Tuple[str, str]] = []
    app_resource_bf_ids: List[Tuple[str, str]] = []
    test_source_bf_ids: List[Tuple[str, str]] = []
    test_resource_bf_ids: List[Tuple[str, str]] = []

    for rel_path, info in sorted(app_tree["file_refs"].items()):
        bf_id = make_id(f"buildfile::app::{rel_path}")
        is_asset = rel_path.endswith(".xcassets")
        section = "Resources" if is_asset else "Sources"
        build_files.append({
            "id": bf_id,
            "file_ref": info["id"],
            "comment": f"{info['name']} in {section}",
        })
        if is_asset:
            app_resource_bf_ids.append((bf_id, info["name"]))
        else:
            app_source_bf_ids.append((bf_id, info["name"]))

    build_files.append({
        "id": seed_json_bf_id,
        "file_ref": seed_json_ref_id,
        "comment": "seed-data.json in Resources",
    })
    app_resource_bf_ids.append((seed_json_bf_id, "seed-data.json"))

    for rel_path, info in sorted(test_tree["file_refs"].items()):
        bf_id = make_id(f"buildfile::test::{rel_path}")
        build_files.append({
            "id": bf_id,
            "file_ref": info["id"],
            "comment": f"{info['name']} in Sources",
        })
        test_source_bf_ids.append((bf_id, info["name"]))

    build_files.append({
        "id": fixtures_json_bf_id,
        "file_ref": fixtures_json_ref_id,
        "comment": "contract-fixtures.json in Resources",
    })
    test_resource_bf_ids.append((fixtures_json_bf_id, "contract-fixtures.json"))

    lines: List[str] = [
        "// !$*UTF8*$!",
        "{",
        "\tarchiveVersion = 1;",
        "\tclasses = {",
        "\t};",
        "\tobjectVersion = 56;",
        "\tobjects = {",
        "",
        "/* Begin PBXBuildFile section */",
    ]

    for bf in build_files:
        lines.append(
            f"\t\t{bf['id']} /* {bf['comment']} */ = {{isa = PBXBuildFile; fileRef = {bf['file_ref']} /* {bf['comment'].split(' in ')[0]} */; }};"
        )
    lines.append("/* End PBXBuildFile section */")
    lines.append("")

    lines.extend([
        "/* Begin PBXContainerItemProxy section */",
        f"\t\t{container_proxy_id} /* PBXContainerItemProxy */ = {{",
        "\t\t\tisa = PBXContainerItemProxy;",
        f"\t\t\tcontainerPortal = {project_id} /* Project object */;",
        "\t\t\tproxyType = 1;",
        f"\t\t\tremoteGlobalIDString = {app_target_id};",
        f"\t\t\tremoteInfo = {PROJECT_NAME};",
        "\t\t};",
        "/* End PBXContainerItemProxy section */",
        "",
        "/* Begin PBXFileReference section */",
        f"\t\t{app_product_ref_id} /* {PROJECT_NAME}.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = {PROJECT_NAME}.app; sourceTree = BUILT_PRODUCTS_DIR; }};",
        f"\t\t{test_product_ref_id} /* {TEST_TARGET_NAME}.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = {TEST_TARGET_NAME}.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};",
        f"\t\t{seed_json_ref_id} /* seed-data.json */ = {{isa = PBXFileReference; lastKnownFileType = text.json; path = \"seed-data.json\"; sourceTree = \"<group>\"; }};",
        f"\t\t{fixtures_json_ref_id} /* contract-fixtures.json */ = {{isa = PBXFileReference; lastKnownFileType = text.json; path = \"contract-fixtures.json\"; sourceTree = \"<group>\"; }};",
    ])

    all_file_refs = {**app_tree["file_refs"], **test_tree["file_refs"]}
    for _, info in sorted(all_file_refs.items()):
        lines.append(
            f"\t\t{info['id']} /* {info['name']} */ = {{isa = PBXFileReference; lastKnownFileType = {info['lastKnownFileType']}; path = {pbx_quote(info['path'])}; sourceTree = \"<group>\"; }};"
        )
    lines.extend([
        "/* End PBXFileReference section */",
        "",
        "/* Begin PBXFrameworksBuildPhase section */",
        f"\t\t{app_frameworks_phase_id} /* Frameworks */ = {{",
        "\t\t\tisa = PBXFrameworksBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        f"\t\t{test_frameworks_phase_id} /* Frameworks */ = {{",
        "\t\t\tisa = PBXFrameworksBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        "/* End PBXFrameworksBuildPhase section */",
        "",
        "/* Begin PBXGroup section */",
        f"\t\t{main_group_id} = {{",
        "\t\t\tisa = PBXGroup;",
        "\t\t\tchildren = (",
        f"\t\t\t\t{app_group_id} /* {PROJECT_NAME} */,",
        f"\t\t\t\t{test_group_id} /* {TEST_TARGET_NAME} */,",
        f"\t\t\t\t{shared_group_id} /* shared */,",
        f"\t\t\t\t{products_group_id} /* Products */,",
        "\t\t\t);",
        "\t\t\tsourceTree = \"<group>\";",
        "\t\t};",
        f"\t\t{shared_group_id} /* shared */ = {{",
        "\t\t\tisa = PBXGroup;",
        "\t\t\tchildren = (",
        f"\t\t\t\t{seed_json_ref_id} /* seed-data.json */,",
        f"\t\t\t\t{fixtures_json_ref_id} /* contract-fixtures.json */,",
        "\t\t\t);",
        "\t\t\tpath = shared;",
        "\t\t\tsourceTree = \"<group>\";",
        "\t\t};",
        f"\t\t{products_group_id} /* Products */ = {{",
        "\t\t\tisa = PBXGroup;",
        "\t\t\tchildren = (",
        f"\t\t\t\t{app_product_ref_id} /* {PROJECT_NAME}.app */,",
        f"\t\t\t\t{test_product_ref_id} /* {TEST_TARGET_NAME}.xctest */,",
        "\t\t\t);",
        "\t\t\tname = Products;",
        "\t\t\tsourceTree = \"<group>\";",
        "\t\t};",
    ])

    for group_dict in [app_tree["groups"], test_tree["groups"]]:
        for _, g in sorted(group_dict.items()):
            lines.append(f"\t\t{g['id']} /* {g['comment']} */ = {{")
            lines.append("\t\t\tisa = PBXGroup;")
            lines.append("\t\t\tchildren = (")
            for cid, cname in sorted(g["children"], key=lambda item: item[1]):
                lines.append(f"\t\t\t\t{cid} /* {cname} */,")
            lines.append("\t\t\t);")
            lines.append(f"\t\t\tpath = {pbx_quote(g['path'])};")
            lines.append("\t\t\tsourceTree = \"<group>\";")
            lines.append("\t\t};")

    lines.extend([
        "/* End PBXGroup section */",
        "",
        "/* Begin PBXNativeTarget section */",
        f"\t\t{app_target_id} /* {PROJECT_NAME} */ = {{",
        "\t\t\tisa = PBXNativeTarget;",
        f"\t\t\tbuildConfigurationList = {app_cfg_list_id} /* Build configuration list for PBXNativeTarget \"{PROJECT_NAME}\" */;",
        "\t\t\tbuildPhases = (",
        f"\t\t\t\t{app_sources_phase_id} /* Sources */,",
        f"\t\t\t\t{app_frameworks_phase_id} /* Frameworks */,",
        f"\t\t\t\t{app_resources_phase_id} /* Resources */,",
        "\t\t\t);",
        "\t\t\tbuildRules = (",
        "\t\t\t);",
        "\t\t\tdependencies = (",
        "\t\t\t);",
        f"\t\t\tname = {PROJECT_NAME};",
        f"\t\t\tproductName = {PROJECT_NAME};",
        f"\t\t\tproductReference = {app_product_ref_id} /* {PROJECT_NAME}.app */;",
        "\t\t\tproductType = \"com.apple.product-type.application\";",
        "\t\t};",
        f"\t\t{test_target_id} /* {TEST_TARGET_NAME} */ = {{",
        "\t\t\tisa = PBXNativeTarget;",
        f"\t\t\tbuildConfigurationList = {test_cfg_list_id} /* Build configuration list for PBXNativeTarget \"{TEST_TARGET_NAME}\" */;",
        "\t\t\tbuildPhases = (",
        f"\t\t\t\t{test_sources_phase_id} /* Sources */,",
        f"\t\t\t\t{test_frameworks_phase_id} /* Frameworks */,",
        f"\t\t\t\t{test_resources_phase_id} /* Resources */,",
        "\t\t\t);",
        "\t\t\tbuildRules = (",
        "\t\t\t);",
        "\t\t\tdependencies = (",
        f"\t\t\t\t{target_dep_id} /* PBXTargetDependency */,",
        "\t\t\t);",
        f"\t\t\tname = {TEST_TARGET_NAME};",
        f"\t\t\tproductName = {TEST_TARGET_NAME};",
        f"\t\t\tproductReference = {test_product_ref_id} /* {TEST_TARGET_NAME}.xctest */;",
        "\t\t\tproductType = \"com.apple.product-type.bundle.unit-test\";",
        "\t\t};",
        "/* End PBXNativeTarget section */",
        "",
        "/* Begin PBXProject section */",
        f"\t\t{project_id} /* Project object */ = {{",
        "\t\t\tisa = PBXProject;",
        "\t\t\tattributes = {",
        "\t\t\t\tBuildIndependentTargetsInParallel = 1;",
        "\t\t\t\tLastSwiftUpdateCheck = 2600;",
        "\t\t\t\tLastUpgradeCheck = 2600;",
        "\t\t\t\tTargetAttributes = {",
        f"\t\t\t\t\t{app_target_id} = {{",
        "\t\t\t\t\t\tCreatedOnToolsVersion = 26.0;",
        "\t\t\t\t\t};",
        f"\t\t\t\t\t{test_target_id} = {{",
        "\t\t\t\t\t\tCreatedOnToolsVersion = 26.0;",
        f"\t\t\t\t\t\tTestTargetID = {app_target_id};",
        "\t\t\t\t\t};",
        "\t\t\t\t};",
        "\t\t\t};",
        f"\t\t\tbuildConfigurationList = {proj_cfg_list_id} /* Build configuration list for PBXProject \"{PROJECT_NAME}\" */;",
        "\t\t\tcompatibilityVersion = \"Xcode 16.0\";",
        "\t\t\tdevelopmentRegion = en;",
        "\t\t\thasScannedForEncodings = 0;",
        "\t\t\tknownRegions = (",
        "\t\t\t\ten,",
        "\t\t\t\tBase,",
        "\t\t\t);",
        f"\t\t\tmainGroup = {main_group_id};",
        f"\t\t\tproductRefGroup = {products_group_id} /* Products */;",
        "\t\t\tprojectDirPath = \"\";",
        "\t\t\tprojectRoot = \"\";",
        "\t\t\ttargets = (",
        f"\t\t\t\t{app_target_id} /* {PROJECT_NAME} */,",
        f"\t\t\t\t{test_target_id} /* {TEST_TARGET_NAME} */,",
        "\t\t\t);",
        "\t\t};",
        "/* End PBXProject section */",
        "",
        "/* Begin PBXResourcesBuildPhase section */",
        f"\t\t{app_resources_phase_id} /* Resources */ = {{",
        "\t\t\tisa = PBXResourcesBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
    ])
    for bfid, name in app_resource_bf_ids:
        lines.append(f"\t\t\t\t{bfid} /* {name} in Resources */,")
    lines.extend([
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        f"\t\t{test_resources_phase_id} /* Resources */ = {{",
        "\t\t\tisa = PBXResourcesBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
    ])
    for bfid, name in test_resource_bf_ids:
        lines.append(f"\t\t\t\t{bfid} /* {name} in Resources */,")
    lines.extend([
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        "/* End PBXResourcesBuildPhase section */",
        "",
        "/* Begin PBXSourcesBuildPhase section */",
        f"\t\t{app_sources_phase_id} /* Sources */ = {{",
        "\t\t\tisa = PBXSourcesBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
    ])
    for bfid, name in app_source_bf_ids:
        lines.append(f"\t\t\t\t{bfid} /* {name} in Sources */,")
    lines.extend([
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        f"\t\t{test_sources_phase_id} /* Sources */ = {{",
        "\t\t\tisa = PBXSourcesBuildPhase;",
        "\t\t\tbuildActionMask = 2147483647;",
        "\t\t\tfiles = (",
    ])
    for bfid, name in test_source_bf_ids:
        lines.append(f"\t\t\t\t{bfid} /* {name} in Sources */,")
    lines.extend([
        "\t\t\t);",
        "\t\t\trunOnlyForDeploymentPostprocessing = 0;",
        "\t\t};",
        "/* End PBXSourcesBuildPhase section */",
        "",
        "/* Begin PBXTargetDependency section */",
        f"\t\t{target_dep_id} /* PBXTargetDependency */ = {{",
        "\t\t\tisa = PBXTargetDependency;",
        f"\t\t\ttarget = {app_target_id} /* {PROJECT_NAME} */;",
        f"\t\t\ttargetProxy = {container_proxy_id} /* PBXContainerItemProxy */;",
        "\t\t};",
        "/* End PBXTargetDependency section */",
        "",
        "/* Begin XCBuildConfiguration section */",
        f"\t\t{proj_dbg_cfg_id} /* Debug */ = {{",
        "\t\t\tisa = XCBuildConfiguration;",
        "\t\t\tbuildSettings = {",
        "\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;",
        "\t\t\t\tCLANG_ENABLE_MODULES = YES;",
        "\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;",
        "\t\t\t\tCODE_SIGN_STYLE = Automatic;",
        "\t\t\t\tCOPY_PHASE_STRIP = NO;",
        "\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;",
        "\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;",
        "\t\t\t\tENABLE_TESTABILITY = YES;",
        "\t\t\t\tENABLE_USER_SCRIPT_SANDBOXING = YES;",
        "\t\t\t\tGCC_DYNAMIC_NO_PIC = NO;",
        "\t\t\t\tGCC_OPTIMIZATION_LEVEL = 0;",
        "\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 18.0;",
        "\t\t\t\tMTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;",
        "\t\t\t\tONLY_ACTIVE_ARCH = YES;",
        "\t\t\t\tSDKROOT = iphoneos;",
        "\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;",
        "\t\t\t\tSWIFT_APPROACHABLE_CONCURRENCY = YES;",
        "\t\t\t\tSWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated;",
        "\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-Onone\";",
        "\t\t\t\tSWIFT_VERSION = 6.0;",
        "\t\t\t};",
        "\t\t\tname = Debug;",
        "\t\t};",
        f"\t\t{proj_rel_cfg_id} /* Release */ = {{",
        "\t\t\tisa = XCBuildConfiguration;",
        "\t\t\tbuildSettings = {",
        "\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;",
        "\t\t\t\tCLANG_ENABLE_MODULES = YES;",
        "\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;",
        "\t\t\t\tCODE_SIGN_STYLE = Automatic;",
        "\t\t\t\tCOPY_PHASE_STRIP = NO;",
        "\t\t\t\tDEBUG_INFORMATION_FORMAT = \"dwarf-with-dsym\";",
        "\t\t\t\tENABLE_NS_ASSERTIONS = NO;",
        "\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;",
        "\t\t\t\tENABLE_USER_SCRIPT_SANDBOXING = YES;",
        "\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 18.0;",
        "\t\t\t\tSDKROOT = iphoneos;",
        "\t\t\t\tSWIFT_APPROACHABLE_CONCURRENCY = YES;",
        "\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;",
        "\t\t\t\tSWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated;",
        "\t\t\t\tSWIFT_VERSION = 6.0;",
        "\t\t\t\tVALIDATE_PRODUCT = YES;",
        "\t\t\t};",
        "\t\t\tname = Release;",
        "\t\t};",
    ])

    for cfg_id, cfg_name in [(app_dbg_cfg_id, "Debug"), (app_rel_cfg_id, "Release")]:
        lines.extend([
            f"\t\t{cfg_id} /* {cfg_name} */ = {{",
            "\t\t\tisa = XCBuildConfiguration;",
            "\t\t\tbuildSettings = {",
            "\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;",
            "\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;",
            "\t\t\t\tCODE_SIGN_STYLE = Automatic;",
            "\t\t\t\tCURRENT_PROJECT_VERSION = 2;",
            "\t\t\t\tGENERATE_INFOPLIST_FILE = YES;",
            "\t\t\t\tINFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;",
            "\t\t\t\tINFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;",
            "\t\t\t\tINFOPLIST_KEY_UILaunchScreen_Generation = YES;",
            "\t\t\t\tINFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = \"UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight\";",
            "\t\t\t\tINFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone = \"UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight\";",
            "\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 18.0;",
            "\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (",
            "\t\t\t\t\t\"$(inherited)\",",
            "\t\t\t\t\t\"@executable_path/Frameworks\",",
            "\t\t\t\t);",
            "\t\t\t\tMARKETING_VERSION = 2.0;",
            "\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.evanfreeman.KnitCraft;",
            "\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";",
            "\t\t\t\tSWIFT_APPROACHABLE_CONCURRENCY = YES;",
            "\t\t\t\tSWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated;",
            "\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;",
            "\t\t\t\tSWIFT_VERSION = 6.0;",
            "\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";",
            "\t\t\t};",
            f"\t\t\tname = {cfg_name};",
            "\t\t};",
        ])

    for cfg_id, cfg_name in [(test_dbg_cfg_id, "Debug"), (test_rel_cfg_id, "Release")]:
        lines.extend([
            f"\t\t{cfg_id} /* {cfg_name} */ = {{",
            "\t\t\tisa = XCBuildConfiguration;",
            "\t\t\tbuildSettings = {",
            "\t\t\t\tBUNDLE_LOADER = \"$(TEST_HOST)\";",
            "\t\t\t\tCODE_SIGN_STYLE = Automatic;",
            "\t\t\t\tCURRENT_PROJECT_VERSION = 2;",
            "\t\t\t\tGENERATE_INFOPLIST_FILE = YES;",
            "\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 18.0;",
            "\t\t\t\tMARKETING_VERSION = 2.0;",
            "\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.evanfreeman.KnitCraftTests;",
            "\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";",
            "\t\t\t\tSWIFT_APPROACHABLE_CONCURRENCY = YES;",
            "\t\t\t\tSWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated;",
            "\t\t\t\tSWIFT_VERSION = 6.0;",
            "\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";",
            "\t\t\t\tTEST_HOST = \"$(BUILT_PRODUCTS_DIR)/KnitCraft.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/KnitCraft\";",
            "\t\t\t};",
            f"\t\t\tname = {cfg_name};",
            "\t\t};",
        ])

    lines.extend([
        "/* End XCBuildConfiguration section */",
        "",
        "/* Begin XCConfigurationList section */",
        f"\t\t{proj_cfg_list_id} /* Build configuration list for PBXProject \"{PROJECT_NAME}\" */ = {{",
        "\t\t\tisa = XCConfigurationList;",
        "\t\t\tbuildConfigurations = (",
        f"\t\t\t\t{proj_dbg_cfg_id} /* Debug */,",
        f"\t\t\t\t{proj_rel_cfg_id} /* Release */,",
        "\t\t\t);",
        "\t\t\tdefaultConfigurationIsVisible = 0;",
        "\t\t\tdefaultConfigurationName = Release;",
        "\t\t};",
        f"\t\t{app_cfg_list_id} /* Build configuration list for PBXNativeTarget \"{PROJECT_NAME}\" */ = {{",
        "\t\t\tisa = XCConfigurationList;",
        "\t\t\tbuildConfigurations = (",
        f"\t\t\t\t{app_dbg_cfg_id} /* Debug */,",
        f"\t\t\t\t{app_rel_cfg_id} /* Release */,",
        "\t\t\t);",
        "\t\t\tdefaultConfigurationIsVisible = 0;",
        "\t\t\tdefaultConfigurationName = Release;",
        "\t\t};",
        f"\t\t{test_cfg_list_id} /* Build configuration list for PBXNativeTarget \"{TEST_TARGET_NAME}\" */ = {{",
        "\t\t\tisa = XCConfigurationList;",
        "\t\t\tbuildConfigurations = (",
        f"\t\t\t\t{test_dbg_cfg_id} /* Debug */,",
        f"\t\t\t\t{test_rel_cfg_id} /* Release */,",
        "\t\t\t);",
        "\t\t\tdefaultConfigurationIsVisible = 0;",
        "\t\t\tdefaultConfigurationName = Release;",
        "\t\t};",
        "/* End XCConfigurationList section */",
        "\t};",
        f"\trootObject = {project_id} /* Project object */;",
        "}",
        "",
    ])

    XCODEPROJ_DIR.mkdir(parents=True, exist_ok=True)
    PBXPROJ_PATH.write_text("\n".join(lines), encoding="utf-8")

    SCHEME_PATH.parent.mkdir(parents=True, exist_ok=True)
    scheme_xml = f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "2600"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{app_target_id}"
               BuildableName = "{PROJECT_NAME}.app"
               BlueprintName = "{PROJECT_NAME}"
               ReferencedContainer = "container:{PROJECT_NAME}.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference
            skipped = "NO"
            parallelizable = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{test_target_id}"
               BuildableName = "{TEST_TARGET_NAME}.xctest"
               BlueprintName = "{TEST_TARGET_NAME}"
               ReferencedContainer = "container:{PROJECT_NAME}.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{app_target_id}"
            BuildableName = "{PROJECT_NAME}.app"
            BlueprintName = "{PROJECT_NAME}"
            ReferencedContainer = "container:{PROJECT_NAME}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{app_target_id}"
            BuildableName = "{PROJECT_NAME}.app"
            BlueprintName = "{PROJECT_NAME}"
            ReferencedContainer = "container:{PROJECT_NAME}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""
    SCHEME_PATH.write_text(scheme_xml, encoding="utf-8")
    print(
        f"GENERATED {PBXPROJ_PATH.relative_to(ROOT)} and {SCHEME_PATH.relative_to(ROOT)} "
        f"({len(app_swift)} app Swift files, {len(test_swift)} test Swift files)"
    )


def verify_delimiters(text: str) -> None:
    """Ensure braces and parens balance outside comments and double-quoted strings."""
    stack: List[str] = []
    i = 0
    n = len(text)
    in_string = False
    while i < n:
        ch = text[i]
        if in_string:
            if ch == "\\":
                i += 2
                continue
            if ch == '"':
                in_string = False
            i += 1
            continue
        if ch == "/" and i + 1 < n and text[i + 1] == "*":
            end = text.find("*/", i + 2)
            if end == -1:
                raise AssertionError("Unterminated block comment in project.pbxproj")
            i = end + 2
            continue
        if ch == "/" and i + 1 < n and text[i + 1] == "/":
            end = text.find("\n", i + 2)
            i = n if end == -1 else end + 1
            continue
        if ch == '"':
            in_string = True
        elif ch in "{(":
            stack.append(ch)
        elif ch in "})":
            if not stack:
                raise AssertionError(f"Unexpected closing delimiter {ch!r}")
            top = stack.pop()
            if (top == "{" and ch != "}") or (top == "(" and ch != ")"):
                raise AssertionError(f"Mismatched delimiters {top!r} and {ch!r}")
        i += 1
    if in_string:
        raise AssertionError("Unterminated string literal in project.pbxproj")
    if stack:
        raise AssertionError(f"Unclosed delimiters in project.pbxproj: {stack}")


def verify() -> None:
    if not PBXPROJ_PATH.is_file():
        raise AssertionError(f"Missing {PBXPROJ_PATH}")
    if not SCHEME_PATH.is_file():
        raise AssertionError(f"Missing {SCHEME_PATH}")

    pbx = PBXPROJ_PATH.read_text(encoding="utf-8")
    verify_delimiters(pbx)

    # Check defined object IDs inside objects = { ... } for uniqueness
    obj_def_ids = re.findall(r"^\t\t([0-9A-F]{24})(?:\s+/\*.*?\*/)?\s*=\s*\{", pbx, flags=re.MULTILINE)
    if len(obj_def_ids) != len(set(obj_def_ids)):
        seen: Set[str] = set()
        dups: Set[str] = set()
        for oid in obj_def_ids:
            if oid in seen:
                dups.add(oid)
            seen.add(oid)
        raise AssertionError(f"Duplicate PBX object IDs: {sorted(dups)}")
    defined_set = set(obj_def_ids)

    # Every 24-hex ID referenced in the file must be defined
    all_refs = set(re.findall(r"\b([0-9A-F]{24})\b", pbx))
    dangling = sorted(all_refs - defined_set)
    if dangling:
        raise AssertionError(f"Dangling PBX UUID references: {dangling}")

    # Verify every Swift file on disk is registered across fileRef, buildFile, and sources
    app_swift = collect_swift_files(APP_DIR)
    test_swift = collect_swift_files(TEST_DIR)
    for fpath in app_swift + test_swift:
        rel = fpath.relative_to(ROOT).as_posix()
        is_test = fpath.is_relative_to(TEST_DIR)
        expected_fileref_id = make_id(f"fileref::{rel}")
        expected_bf_id = make_id(f"buildfile::{'test' if is_test else 'app'}::{rel}")
        if expected_fileref_id not in defined_set:
            raise AssertionError(f"Unregistered Swift fileRef: {rel}")
        if expected_bf_id not in defined_set:
            raise AssertionError(f"Unregistered Swift buildFile: {rel}")
        if fpath.name not in pbx:
            raise AssertionError(f"Filename missing from pbxproj: {fpath.name}")

    # Verify Assets.xcassets and shared JSON files in PBXResourcesBuildPhase
    asset_bf_id = make_id(f"buildfile::app::{PROJECT_NAME}/Assets.xcassets")
    if asset_bf_id not in defined_set or "Assets.xcassets in Resources" not in pbx:
        raise AssertionError("Assets.xcassets is not registered in PBXResourcesBuildPhase")
    seed_bf_id = make_id("buildfile::app::shared/seed-data.json")
    if seed_bf_id not in defined_set or "seed-data.json in Resources" not in pbx:
        raise AssertionError("shared/seed-data.json is not registered in app PBXResourcesBuildPhase")
    fixtures_bf_id = make_id("buildfile::test::shared/contract-fixtures.json")
    if fixtures_bf_id not in defined_set or "contract-fixtures.json in Resources" not in pbx:
        raise AssertionError("shared/contract-fixtures.json is not registered in test PBXResourcesBuildPhase")
    if "SWIFT_VERSION = 6.0;" not in pbx:
        raise AssertionError("Expected SWIFT_VERSION = 6.0; in project.pbxproj")
    if "IPHONEOS_DEPLOYMENT_TARGET = 18.0;" not in pbx:
        raise AssertionError("Expected IPHONEOS_DEPLOYMENT_TARGET = 18.0; in project.pbxproj")

    # Verify scheme XML and target BlueprintIdentifiers
    tree = ET.parse(SCHEME_PATH)
    scheme_ids = [el.attrib["BlueprintIdentifier"] for el in tree.findall(".//BuildableReference")]
    expected_app_id = make_id(f"target::{PROJECT_NAME}")
    expected_test_id = make_id(f"target::{TEST_TARGET_NAME}")
    if expected_app_id not in scheme_ids:
        raise AssertionError(f"Scheme missing app target ID {expected_app_id}")
    if expected_test_id not in scheme_ids:
        raise AssertionError(f"Scheme missing test target ID {expected_test_id}")
    for sid in scheme_ids:
        if sid not in defined_set:
            raise AssertionError(f"Scheme references undefined BlueprintIdentifier {sid}")

    # Ensure no stray Info.plist when GENERATE_INFOPLIST_FILE = YES
    stray_plists = list(APP_DIR.rglob("Info.plist")) + list(TEST_DIR.rglob("Info.plist"))
    if stray_plists:
        raise AssertionError(f"Unexpected Info.plist files found: {stray_plists}")

    print(
        f"VERIFIED: {len(app_swift)} app Swift files, {len(test_swift)} test Swift files, "
        f"{len(defined_set)} PBX objects, 0 duplicates, 0 dangling references, valid xcscheme."
    )


if __name__ == "__main__":
    if "--verify" in sys.argv:
        verify()
    else:
        generate()
        verify()
