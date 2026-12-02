const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

pub fn task1(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    //roygbvr
    //0123456

    var distance: u16 = 0;
    var position: u16 = 0;
    const program: []const u8 = input.items[0];
    for (program) |instr| { 
        const new_pos: u16 = switch (instr) {
            'r' => 0,
            'o' => 1,
            'y' => 2,
            'g' => 3,
            'b' => 4,
            'v' => 5,
            else => unreachable
        };
        if (new_pos <= position) distance += 6;
        position = new_pos;
    }

    return distance + position;
}

pub fn task2(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    const program: []const u8 = input.items[0];

    var r_count: u16 = 0;
    var o_count: u16 = 0;
    var y_count: u16 = 0;
    var g_count: u16 = 0;
    var b_count: u16 = 0;
    var v_count: u16 = 0;
    for (program) |instr| { 
        switch (instr) {
            'r' => r_count += 1,
            'o' => o_count += 1,
            'y' => y_count += 1,
            'g' => g_count += 1,
            'b' => b_count += 1,
            'v' => v_count += 1,
            else => unreachable
        }
    }

    var distance: i64 = 0;
    distance += r_count * 6;

    if (v_count > 0) {
        distance += 5;
        distance += (v_count-1) * 6;
    }
    if (b_count > 0) {
        distance += @mod(4-(@mod(distance, 6)),6);
        distance += (b_count-1) * 6;
    }
    if (g_count > 0) {
        distance += @mod(3-(@mod(distance, 6)),6);
        distance += (g_count-1) * 6;
    }
    if (y_count > 0) {
        distance += @mod(2-(@mod(distance, 6)),6);
        distance += (y_count-1) * 6;
    }
    if (o_count > 0) {
        distance += @mod(1-(@mod(distance, 6)),6);
        distance += (o_count-1) * 6;
    }

    return distance;
}
