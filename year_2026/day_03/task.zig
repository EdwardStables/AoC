const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

pub fn task1(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var match: i64 = 0;
    var masks = std.mem.zeroes([141]u141);

    for (input.items, 0..) |line, line_number| {
        for (line, 0..) |c, i| {
            if (c == '#') masks[line_number] |= @as(u141, 1) << @as(u8, @intCast(i));
        }
    }

    for (0..input.items.len) |l1| {
        for ((l1 + 1)..input.items.len) |l2| {
            const shared = masks[l1] & masks[l2];
            const diff: u8 = @intCast(l2 - l1);
            match += @popCount((shared >> diff) & shared);
        }
    }

    return match;
}

pub fn task2(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var match: i64 = 0;
    const W = input.items[0].len;
    const H = input.items.len;
    for (0..H) |start_y| {
        for (0..W) |start_x| {
            if (input.items[start_y][start_x] != '#') continue;
            for (start_y..H) |end_y| {
                for ((start_x + 1)..W) |end_x| {
                    if (input.items[end_y][end_x] != '#') continue;
                    const x_change = end_x - start_x;
                    const y_change = end_y - start_y;
                    if (y_change > end_x) continue;
                    const br_y = end_y + x_change;
                    const br_x = end_x - y_change;
                    if (br_y >= H) continue;
                    if (x_change > br_x) continue;
                    if (input.items[br_y][br_x] != '#') continue;

                    const bl_y = br_y - y_change;
                    const bl_x = br_x - x_change;
                    if (input.items[bl_y][bl_x] != '#') continue;

                    match += 1;
                }
            }
        }
    }

    return match;
}

//#.###
//.##.#
//##.##
//.#.#.
//.##.#
//
//..#....
//....#..
//.#....#
//...#...
//#....#.
//..#....
//....#..
