const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

pub fn task1(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var match: i64 = 0; 
    for (0..input.items.len) |start_y| {
        for (0..input.items[0].len) |start_x| {
            if (input.items[start_y][start_x] != '#') continue;
            const y_space = input.items.len - start_y;
            const x_space = input.items[0].len - start_x;
            const max_square = if (y_space < x_space) y_space else x_space;
            for (1..max_square) |s| {
                if (input.items[start_y+s][start_x] != '#') continue;
                if (input.items[start_y][start_x+s] != '#') continue;
                if (input.items[start_y+s][start_x+s] != '#') continue;
                match += 1;
            }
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
