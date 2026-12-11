const std = @import("std");
const config = @import("config");
const aoc = @import("aoc_util.zig");
const vis = @import("aoc_vis.zig");

//const Task = fn (std.mem.Allocator, *std.ArrayList([]const u8), *vis.Vis) aoc.TaskErrors!i64;
const Task = fn (*aoc.IO) aoc.TaskErrors!void;
const TaskPair = struct {
    a: Task,
    b: Task,
};

const RunnerErrors = error{ OptionError, ResultMismatchError };

fn get_tasks(comptime year: u32, comptime day: u32) TaskPair {
    const file = switch (year) {
        2019 => switch (day) {
            1 => @import("year_2019/day_01/task.zig"),
            2 => @import("year_2019/day_02/task.zig"),
            3 => @import("year_2019/day_03/task.zig"),
            4 => @import("year_2019/day_04/task.zig"),
            5 => @import("year_2019/day_05/task.zig"),
            6 => @import("year_2019/day_06/task.zig"),
            7 => @import("year_2019/day_07/task.zig"),
            8 => @import("year_2019/day_08/task.zig"),
            9 => @import("year_2019/day_09/task.zig"),
            10 => @import("year_2019/day_10/task.zig"),
            11 => @import("year_2019/day_11/task.zig"),
            12 => @import("year_2019/day_12/task.zig"),
            else => @compileError("Unknown day defined."),
        },
        2024 => switch (day) {
            1 => @import("year_2024/day_01/task.zig"),
            2 => @import("year_2024/day_02/task.zig"),
            3 => @import("year_2024/day_03/task.zig"),
            4 => @import("year_2024/day_04/task.zig"),
            5 => @import("year_2024/day_05/task.zig"),
            6 => @import("year_2024/day_06/task.zig"),
            7 => @import("year_2024/day_07/task.zig"),
            8 => @import("year_2024/day_08/task.zig"),
            9 => @import("year_2024/day_09/task.zig"),
            10 => @import("year_2024/day_10/task.zig"),
            11 => @import("year_2024/day_11/task.zig"),
            12 => @import("year_2024/day_12/task.zig"),
            13 => @import("year_2024/day_13/task.zig"),
            14 => @import("year_2024/day_14/task.zig"),
            15 => @import("year_2024/day_15/task.zig"),
            16 => @import("year_2024/day_16/task.zig"),
            17 => @import("year_2024/day_17/task.zig"),
            18 => @import("year_2024/day_18/task.zig"),
            19 => @import("year_2024/day_19/task.zig"),
            20 => @import("year_2024/day_20/task.zig"),
            21 => @import("year_2024/day_21/task.zig"),
            22 => @import("year_2024/day_22/task.zig"),
            23 => @import("year_2024/day_23/task.zig"),
            else => @compileError("Unknown day defined."),
        },
        2025 => switch (day) {
            1 => @import("year_2025/day_01/task.zig"),
            2 => @import("year_2025/day_02/task.zig"),
            3 => @import("year_2025/day_03/task.zig"),
            4 => @import("year_2025/day_04/task.zig"),
            5 => @import("year_2025/day_05/task.zig"),
            6 => @import("year_2025/day_06/task.zig"),
            7 => @import("year_2025/day_07/task.zig"),
            8 => @import("year_2025/day_08/task.zig"),
            9 => @import("year_2025/day_09/task.zig"),
            10 => @import("year_2025/day_10/task.zig"),
            11 => @import("year_2025/day_11/task.zig"),
            12 => @import("year_2025/day_12/task.zig"),
            else => @compileError("Unknown day defined."),
        },
        2026 => switch (day) {
            1 => @import("year_2026/day_01/task.zig"),
            2 => @import("year_2026/day_02/task.zig"),
            3 => @import("year_2026/day_03/task.zig"),
            4 => @import("year_2026/day_04/task.zig"),
            7 => @import("year_2026/day_07/task.zig"),
            8 => @import("year_2026/day_08/task.zig"),
            10 => @import("year_2026/day_10/task.zig"),
            11 => @import("year_2026/day_11/task.zig"),
            else => @compileError("Unknown day defined."),
        },
        else => @compileError("Unknown year defined."),
    };

    return .{ .a = file.task1, .b = file.task2 };
}

fn read_input(alloc: std.mem.Allocator, io: std.Io, output: *std.ArrayList([]const u8), year: u32, day: u32, test_input: bool) !void {
    const file = if (test_input) "test" else "data";
    const filename = try std.fmt.allocPrint(alloc, "year_{d}/day_{d:0>2}/{s}.txt", .{ year, day, file });
    defer alloc.free(filename);

    const f = try std.Io.Dir.openFile(std.Io.Dir.cwd(), io, filename, .{});
    defer std.Io.File.close(f, io);

    var buf: [1024 * 256]u8 = undefined; //TODO this might need to be bigger

    var reader = std.Io.File.reader(f, io, &buf);

    var line_writer = std.Io.Writer.Allocating.init(alloc);
    defer line_writer.deinit();

    while (reader.interface.streamDelimiter(&line_writer.writer, '\n')) |_| {
        const line = line_writer.written();
        try output.append(alloc, try std.fmt.allocPrint(alloc, "{s}", .{line}));
        line_writer.clearRetainingCapacity();
        reader.interface.toss(1);
    } else |err| if (err != error.EndOfStream) return err;
}

const Options = struct {
    run_task1: bool = false,
    run_task2: bool = false,
    iterations: u32 = 1,
    test_input: bool = false,
    visualise: bool = false,
};

fn get_options(args: std.process.Args) !Options {
    var it = args.iterate();
    defer it.deinit();

    var options: Options = .{};

    var count_option_on_next = false;

    _ = it.next(); //program path
    while (it.next()) |arg| {
        if (count_option_on_next) {
            options.iterations = try std.fmt.parseInt(u32, arg, 10);
            count_option_on_next = false;
        } else if (std.mem.eql(u8, arg, "--t1")) {
            options.run_task1 = true;
        } else if (std.mem.eql(u8, arg, "--t2")) {
            options.run_task2 = true;
        } else if (std.mem.eql(u8, arg, "--test")) {
            options.test_input = true;
        } else if (std.mem.eql(u8, arg, "--number")) {
            count_option_on_next = true;
        } else if (std.mem.eql(u8, arg, "--visualise")) {
            options.visualise = true;
        } else {
            std.log.err("Unknown argument {s}", .{arg});
            return error.OptionError;
        }
    }

    return options;
}

const RunResult = struct {
    int_value: ?i64 = null,
    str_value: [100]u8 = undefined,
    str_len: u8 = 0,
    time: i96 = 0,

    fn value_from_io(self: *RunResult, io: aoc.IO) void {
        if (io.output) |i| {
            self.int_value = i;
        } else {
            for (0..100) |i| {
                self.str_value[i] = if (i < io.output_string_len) io.output_string[i] else 0;
            }
            self.str_len = io.output_string_len;
        }
    }

    fn compare_value(self: RunResult, other: RunResult) bool {
        if (self.int_value != null) {
            return self.int_value.? == (other.int_value orelse return false);
        }

        for (0..100) |i| {
            if (self.str_len != other.str_len) return false;
            if (self.str_value[i] != other.str_value[i]) return false;
            if (self.str_value[i] == 0) break;
        }

        return true;
    }
};

fn do_run(alloc: std.mem.Allocator, io: std.Io, iterations: u64, func: Task, input: *std.ArrayList([]const u8), visualise: bool) !RunResult {
    var v = try vis.Vis.init(visualise, alloc);
    defer v.deinit();
    var result: RunResult = .{};
    for (0..iterations) |i| {
        var aoc_io = aoc.IO.init(alloc, input);
        const start_time = std.Io.Clock.now(.real, io);
        //const res = try func(alloc, input, &v);
        try func(&aoc_io);
        const end_time = std.Io.Clock.now(.real, io);
        v.enable = false; //guaruntee that only the first one saves events
        var local_result: RunResult = .{};
        local_result.time = std.Io.Timestamp.durationTo(start_time, end_time).toNanoseconds();
        local_result.value_from_io(aoc_io);
        
        if (i == 0) {
            result = local_result;
        } else if (!result.compare_value(local_result)) {
            std.log.err("Mismatch error on iteration {d}", .{ i });
            return error.OptionError;
        }

        result.time += local_result.time;
    }

    if (visualise) v.print_events();

    return result;
}

pub fn main(init: std.process.Init) !void {
    const tasks = get_tasks(config.year, config.day);
    var alloc = std.heap.DebugAllocator(.{}){};
    defer _ = alloc.deinit();

    const options = try get_options(init.minimal.args);

    var input = try std.ArrayList([]const u8).initCapacity(alloc.allocator(), 256);
    defer input.deinit(alloc.allocator());

    try read_input(alloc.allocator(), init.io, &input, config.year, config.day, options.test_input);
    defer {
        for (input.items) |s| {
            alloc.allocator().free(s);
        }
    }

    const t1 = if (options.run_task1)
        try do_run(alloc.allocator(), init.io, options.iterations, tasks.a, &input, options.visualise)
    else
        RunResult{};

    const t2 = if (options.run_task2)
        try do_run(alloc.allocator(), init.io, options.iterations, tasks.b, &input, options.visualise)
    else
        RunResult{};

    var stdout_buf: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buf);
    const stdout = &stdout_writer.interface;
    try stdout.print("Run {d} Day {d} {d} Iterations\n", .{ config.year, config.day, options.iterations });

    if (t1.int_value) |iv| {
        try stdout.print("1 {s} {d} {d}\n", .{ if (options.run_task1) "Enabled" else "Disabled", iv, t1.time });
    } else {
        try stdout.print("1 {s} {s} {d}\n", .{ if (options.run_task1) "Enabled" else "Disabled", if (t1.str_len > 0) t1.str_value[0..t1.str_len] else "-", t1.time });
    }

    if (t2.int_value) |iv| {
        try stdout.print("2 {s} {d} {d}\n", .{ if (options.run_task2) "Enabled" else "Disabled", iv, t2.time });
    } else {
        try stdout.print("2 {s} {s} {d}\n", .{ if (options.run_task2) "Enabled" else "Disabled", if (t2.str_len > 0) t2.str_value[0..t2.str_len] else "-", t2.time });
    }

    try stdout.flush();
}
