const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

pub fn task1(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var counts = std.mem.zeroes([1000]u16);

    for (input.items) |line| {
        counts[aoc.intParse(usize, line)] += 1;
    }

    var top1_count: u16 = 0;
    var top2_count: u16 = 0;
    var top3_count: u16 = 0;
    var top1_val: usize = 0;
    var top2_val: usize = 0;
    var top3_val: usize = 0;

    for (0.., counts) |s, c| {
        if (c > top3_count) {
            top3_count = c;
            top3_val = s;
        }

        if (c > top2_count) {
            top3_count = top2_count;
            top3_val = top2_val;
            top2_count = c;
            top2_val = s;
        }

        if (c > top1_count) {
            top3_count = top2_count;
            top3_val = top2_val;
            top2_count = top1_count;
            top2_val = top1_val;
            top1_count = c;
            top1_val = s;
        }
    }

    return @intCast(top1_val * top2_val * top3_val);
}

pub fn task2(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var counts = std.mem.zeroes([1000]u16);

    for (input.items) |line| {
        counts[aoc.intParse(usize, line)] += 1;
    }

    var top1_count: u16 = 1000;
    var top2_count: u16 = 1000;
    var top3_count: u16 = 1000;
    var top1_val: usize = 0;
    var top2_val: usize = 0;
    var top3_val: usize = 0;

    for (0.., counts) |s, c| {
        if (c == 0) continue;
        if (c < top3_count) {
            top3_count = c;
            top3_val = s;
        }

        if (c < top2_count) {
            top3_count = top2_count;
            top3_val = top2_val;
            top2_count = c;
            top2_val = s;
        }

        if (c < top1_count) {
            top3_count = top2_count;
            top3_val = top2_val;
            top2_count = top1_count;
            top2_val = top1_val;
            top1_count = c;
            top1_val = s;
        }
    }

    return @intCast(top1_val * top2_val * top3_val);
}
