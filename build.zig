const std = @import("std");
const zon_file = @import("build.zig.zon");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const build_version =
        b.option([]const u8, "version", "Application version string") orelse zon_file.version;

    const zig_version = "0.17.0"; // TODO: Change it to dynamic zig version fetch

    const exe = b.addExecutable(.{
        .name = "zit",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    const options = b.addOptions();
    options.addOption([]const u8, "version", build_version);
    options.addOption([]const u8, "zig_version", zig_version);
    exe.root_module.addOptions("config", options);

    b.installArtifact(exe);
}
