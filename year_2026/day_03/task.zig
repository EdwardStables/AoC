const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

pub fn task1(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var match: i64 = 0; 
    var masks = std.mem.zeroes([141]u141);

    for (input.items, 0..) |line, line_number| {
        for (line, 0..) |c, i| {
            if (c == '#') masks[line_number] |= @as(u141,1) << @as(u8,@intCast(i));
        }
    }

    for (0..input.items.len) |l1| {
        for ((l1+1)..input.items.len) |l2| {
            const shared = masks[l1] & masks[l2];
            const diff: u8 = @intCast(l2-l1);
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
            for (1..W) |square_edge| {
                for (0..square_edge) |dent| {
                    const d: i16 = @intCast(dent);
                    const s: i16 = @intCast(square_edge);
                    const tl_x: i16 = @intCast(start_x);
                    const tl_y: i16 = @intCast(start_y);
                    const tr_x: i16 = tl_x + s - d;
                    const tr_y: i16 = tl_y + 0 + d;
                    const br_x: i16 = tr_x + 0 - d;
                    const br_y: i16 = tr_y + s - d;
                    const bl_x: i16 = br_x - s + d;
                    const bl_y: i16 = br_y + 0 - d;

                    if (tr_x < 0 or br_x < 0 or bl_x < 0) continue;
                    if (tr_y < 0 or br_y < 0 or bl_y < 0) continue;
                    if (tr_x >= W or br_x >= W or bl_x >= W) continue;
                    if (tr_y >= H or br_y >= H or bl_y >= H) continue;

                    if (input.items[@intCast(tr_y)][@intCast(tr_x)] != '#') continue;
                    if (input.items[@intCast(br_y)][@intCast(br_x)] != '#') continue;
                    if (input.items[@intCast(bl_y)][@intCast(bl_x)] != '#') continue;
                    match += 1;
                }
            }
        }
    }

    return match;
}
