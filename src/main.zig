const std = @import("std");
const config = @import("config");

const print = std.debug.print;
const strCmp = std.mem.eql;
const directory = std.Io.Dir;
const heap_pg_alloc = std.heap.page_allocator;
const exitProcess = std.process.exit;

const SUCCESS_CODE: u8 = 0;
const ERROR_CODE: u8 = 1;

const DEFAULT_BRANCH = "main";
const OBJECT_DIR = "objects";
const REF_HEAD_DIR = "refs/heads";

pub fn main(init: std.process.Init) !u8 {
    const io = init.io;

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

    if (strCmp(u8, cmd, "init")) {
        return intializeRepo(io);
    }

    print("zit: unknown command '{s}'. Run 'zit --help' for usage.\n", .{cmd});
    return ERROR_CODE;
}

fn intializeRepo(io: std.Io) !u8 {
    // Initialized empty Git repository in /home/suwe/Projects/foo/.git/

    const cwd = directory.cwd();
    const cwd_alloc = heap_pg_alloc;

    const cwd_abs_path = try cwd.realPathFileAlloc(io, ".", cwd_alloc);
    defer cwd_alloc.free(cwd_abs_path);

    // TODO: Check whether .zit already exists or not.
    // TODO: check whether the user has access to create or delete directories or not.

    // Creating .zit folder, its sub folders and files
    try cwd.createDirPath(io, ".zit");

    const default_branch = DEFAULT_BRANCH; // get it from ~/.zitconfig -> defaultBranch: main or master

    var zit_dir = try cwd.openDir(io, ".zit", .{});
    defer zit_dir.close(io);

    const zit_dir_alloc = heap_pg_alloc;
    const zit_dir_abs_path = try zit_dir.realPathFileAlloc(io, ".", zit_dir_alloc);
    defer zit_dir_alloc.free(zit_dir_abs_path);

    try zit_dir.createDirPath(io, OBJECT_DIR);
    try zit_dir.createDirPath(io, REF_HEAD_DIR);

    const head_file = try zit_dir.createFile(io, "HEAD", .{});
    defer head_file.close(io);

    var file_writer = head_file.writer(io, &.{});
    try file_writer.interface.print("ref: {s}/{s}\n", .{ REF_HEAD_DIR, default_branch });
    try file_writer.interface.flush();

    print("Initialized empty Zit repository in {s}/\n", .{zit_dir_abs_path});

    return SUCCESS_CODE;
}

fn printVersion() void {
    print("zit version: {s}\n", .{config.version});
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
