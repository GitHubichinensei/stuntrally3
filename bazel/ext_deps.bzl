"""Module extension that fetches large external C++ deps via http_archive."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")

def _ext_deps_impl(mctx):
    # --- OGRE Next ---
    http_archive(
        name = "ogre_next",
        urls = ["https://github.com/OGRECave/ogre-next/archive/refs/tags/v3.0.0.tar.gz"],
        sha256 = "7818085243018178730bdbe85a84d358e49b3b19e3ff65e02d33b008e778210d",
        strip_prefix = "ogre-next-3.0.0",
        build_file = Label("//bazel/ogre:ogre_next.BUILD"),
    )

    # --- MyGUI Next ---
    http_archive(
        name = "mygui_next",
        urls = ["https://github.com/cryham/mygui-next/archive/a1490ffe01d503c31a00d8277007ffcb27a4258e.tar.gz"],
        sha256 = "ce08579fa7ce1bf8229f56a4a5717ba5b2f612f2831dc23470c951e9f7b5f4b8",
        strip_prefix = "mygui-next-a1490ffe01d503c31a00d8277007ffcb27a4258e",
        build_file = Label("//bazel/mygui:mygui_next.BUILD"),
        patches = [Label("//bazel/mygui:mygui_next_api_fix.patch")],
        patch_args = ["-p1"],
    )

    # --- ENet ---
    http_archive(
        name = "enet",
        urls = ["https://github.com/lsalzman/enet/archive/refs/tags/v1.3.17.tar.gz"],
        sha256 = "1e0b4bc0b7127a2d779dd7928f0b31830f5b3dcb7ec9588c5de70033e8d2434a",
        strip_prefix = "enet-1.3.17",
        build_file_content = """
load("@rules_cc//cc:defs.bzl", "cc_library")
cc_library(
    name = "cc",
    srcs = glob(["*.c"]),
    hdrs = glob(["include/**/*.h"]),
    includes = ["include"],
    visibility = ["//visibility:public"],
)
""",
    )

    # --- libogg ---
    http_archive(
        name = "libogg",
        urls = ["https://github.com/xiph/ogg/archive/refs/tags/v1.3.5.tar.gz"],
        sha256 = "f6f1b04cfa4e98b70ffe775d5e302d9c6b98541f05159af6de2d6617817ed7d6",
        strip_prefix = "ogg-1.3.5",
        build_file_content = """
load("@rules_cc//cc:defs.bzl", "cc_library")
cc_library(
    name = "cc",
    srcs = glob(["src/*.c"]) + glob(["src/*.h"]),
    hdrs = glob(["include/**/*.h"]),
    includes = ["include"],
    visibility = ["//visibility:public"],
)
""",
    )

    # --- libvorbis ---
    http_archive(
        name = "libvorbis",
        urls = ["https://github.com/xiph/vorbis/archive/refs/tags/v1.3.7.tar.gz"],
        sha256 = "270c76933d0934e42c5ee0a54a36280e2d87af1de3cc3e584806357e237afd13",
        strip_prefix = "vorbis-1.3.7",
        build_file_content = """
load("@rules_cc//cc:defs.bzl", "cc_library")
cc_library(
    name = "cc",
    srcs = glob(["lib/*.c"], exclude = ["lib/psytune.c", "lib/tone.c", "lib/barkmel.c"]) + glob(["lib/**/*.h"]),
    hdrs = glob(["include/**/*.h"]),
    includes = ["include", "lib"],
    deps = ["@libogg//:cc"],
    visibility = ["//visibility:public"],
)
""",
    )

    # --- OpenAL Soft ---
    http_archive(
        name = "openal",
        urls = ["https://github.com/kcat/openal-soft/archive/refs/tags/1.23.1.tar.gz"],
        sha256 = "dfddf3a1f61059853c625b7bb03de8433b455f2f79f89548cbcbd5edca3d4a4a",
        strip_prefix = "openal-soft-1.23.1",
        build_file_content = """
load("@rules_cc//cc:defs.bzl", "cc_library")
cc_library(
    name = "cc",
    hdrs = glob(["include/**/*.h"]),
    includes = ["include"],
    visibility = ["//visibility:public"],
)
""",
    )

    # --- SDL2 ---
    http_archive(
        name = "sdl2",
        urls = ["https://github.com/libsdl-org/SDL/releases/download/release-2.30.9/SDL2-2.30.9.tar.gz"],
        sha256 = "24b574f71c87a763f50704bbb630cbe38298d544a1f890f099a4696b1d6beba4",
        strip_prefix = "SDL2-2.30.9",
        build_file_content = """
load("@rules_cc//cc:defs.bzl", "cc_library")
cc_library(
    name = "cc",
    hdrs = glob(["include/*.h"]),
    includes = ["include"],
    visibility = ["//visibility:public"],
)
""",
    )

    # --- Bullet3 ---
    http_archive(
        name = "bullet",
        urls = ["https://github.com/bulletphysics/bullet3/archive/refs/tags/3.25.tar.gz"],
        sha256 = "c45afb6399e3f68036ddb641c6bf6f552bf332d5ab6be62f7e6c54eda05ceb77",
        strip_prefix = "bullet3-3.25",
        patch_cmds = [
            """python3 -c "import pathlib; p = pathlib.Path('src/LinearMath/btAlignedAllocator.h'); t = p.read_text(); t = t.replace('void*()(', 'void*(*)('); t = t.replace('void()(', 'void(*)('); p.write_text(t)" """,
        ],
        build_file_content = """
load("@rules_cc//cc:defs.bzl", "cc_library")
cc_library(
    name = "cc",
    srcs = glob([
        "src/BulletCollision/**/*.cpp",
        "src/BulletDynamics/**/*.cpp",
        "src/LinearMath/**/*.cpp",
        "Extras/Serialize/BulletFileLoader/*.cpp",
        "Extras/Serialize/BulletWorldImporter/*.cpp",
    ]),
    hdrs = glob([
        "src/**/*.h",
        "Extras/Serialize/BulletFileLoader/*.h",
        "Extras/Serialize/BulletWorldImporter/*.h",
    ]),
    includes = ["src", "Extras/Serialize"],
    visibility = ["//visibility:public"],
)
""",
    )

ext_deps = module_extension(implementation = _ext_deps_impl)
