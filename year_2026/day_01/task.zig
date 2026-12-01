const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

pub fn task1(alloc: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var counts = std.StringHashMap(u16).init(alloc);
    defer counts.deinit();

    for (input.items) |line| {
        try counts.put(line, (counts.get(line) orelse 0) + 1);
    }

    var top1_count: u16 = 0;
    var top2_count: u16 = 0;
    var top3_count: u16 = 0;
    var top1_val: usize = 0;
    var top2_val: usize = 0;
    var top3_val: usize = 0;

    var it = counts.iterator();
    while (it.next()) |e| {
        const s = e.key_ptr.*;
        const c = e.value_ptr.*;

        if (c > top3_count) {
            top3_count = c;
            top3_val = aoc.intParse(usize, s);
        }

        if (c > top2_count) {
            top3_count = top2_count;
            top3_val = top2_val;
            top2_count = c;
            top2_val = aoc.intParse(usize, s);
        }

        if (c > top1_count) {
            top3_count = top2_count;
            top3_val = top2_val;
            top2_count = top1_count;
            top2_val = top1_val;
            top1_count = c;
            top1_val = aoc.intParse(usize, s);
        }
    }

    return @intCast(top1_val * top2_val * top3_val);
}

pub fn task2(alloc: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var counts = std.StringHashMap(u16).init(alloc);
    defer counts.deinit();

    for (input.items) |line| {
        try counts.put(line, (counts.get(line) orelse 0) + 1);
    }

    var top1_count: u16 = 1000;
    var top2_count: u16 = 1000;
    var top3_count: u16 = 1000;
    var top1_val: usize = 0;
    var top2_val: usize = 0;
    var top3_val: usize = 0;

    var it = counts.iterator();
    while (it.next()) |e| {
        const s = e.key_ptr.*;
        const c = e.value_ptr.*;

        if (c < top3_count) {
            top3_count = c;
            top3_val = aoc.intParse(usize, s);
        }

        if (c < top2_count) {
            top3_count = top2_count;
            top3_val = top2_val;
            top2_count = c;
            top2_val = aoc.intParse(usize, s);
        }

        if (c < top1_count) {
            top3_count = top2_count;
            top3_val = top2_val;
            top2_count = top1_count;
            top2_val = top1_val;
            top1_count = c;
            top1_val = aoc.intParse(usize, s);
        }
    }

    return @intCast(top1_val * top2_val * top3_val);
}
