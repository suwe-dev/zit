const std = @import("std");
const config = @import("config");

const print = std.debug.print;
const strCmp = std.mem.eql;
const exitProcess = std.process.exit;

const SUCCESS_CODE: u8 = 0;
const ERROR_CODE: u8 = 1;

pub fn main(init: std.process.Init) !u8 {
    var argvItr = try init.minimal.args.iterateAllocator(init.gpa);
    defer argvItr.deinit();
    _ = argvItr.next(); // argv[0]: program'sown path, so we ignore it

    const cmd = argvItr.next() orelse {
        print("zit: missing command. Run 'zit --help' for usage.\n", .{});
        return ERROR_CODE;
    };

    if (strCmp(u8, cmd, "--version") or strCmp(u8, cmd, "-v")) {
        printVersion();
        return SUCCESS_CODE;
    }

    if (strCmp(u8, cmd, "--help") or strCmp(u8, cmd, "-h")) {
        printHelp();
        return SUCCESS_CODE;
    }

    print("zit: unknown command '{s}'. Run 'zit --help' for usage.\n", .{cmd});
    return ERROR_CODE;
}

fn printVersion() void {
    print("zit Version: {s}\n" ++ "Zig version: {s}\n", .{ config.version, config.zig_version });
}

fn printHelp() void {
    print(
        \\Usage: zit <COMMAND> [ARGS]
        \\
        \\Description:
        \\  zit is a small Git-like version control system.
        \\  It tracks snapshots of your files in a .zit/ folder.
        \\
        \\Commands:
        \\  init                     Create an empty repository in the current folder
        \\  add <paths>...           Stage files (folders are added recursively)
        \\  status                   Show staged, modified and untracked files
        \\  commit -m <message>      Save the staged snapshot as a new commit
        \\  log                      Show the commit history of the current branch
        \\  branch [<name>]          List branches, or create one at the current commit
        \\  switch <name>            Switch to another branch
        \\
        \\Options:
        \\  -h, --help               Show this help message and exit
        \\  -v, --version            Show version information
        \\
    , .{});
}
