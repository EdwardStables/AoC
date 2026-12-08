const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

fn char_at_index(i: u64, seed: []const u8) u8 {
    //std.debug.print("Find index: {d}\n", .{i});
    if (i < seed.len) {
        return seed[i];
    }

    var N:u64 = 1;
    var this_N_start = seed.len;
    while (true) {
        const next_N_start = seed.len + (N*(N+1) / 2);
        if (next_N_start > i) {
            const offs = next_N_start - i - 1;
            //std.debug.print("Recurse: N start:{d} N+1 start: {d} N:{d} offs:{d}\n", .{this_N_start, next_N_start, N, offs});
            return char_at_index(@intCast(N-1+offs), seed);
        } else {
            N += 1;
            this_N_start = next_N_start;
        }
    }
}

pub fn task1(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    const seed: []const u8 = input.items[0][6..];
    const S = aoc.intParse(u16, input.items[1][16..]);
    const L = aoc.intParse(u16, input.items[2][17..]);
    for (0..L) |l| {
        std.debug.print("{c}", .{char_at_index(@intCast(S+l-1), seed)});
    }
    std.debug.print("\n", .{});
    return 0;
}

pub fn task2(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    const seed: []const u8 = input.items[0][6..];
    const S: u64 = aoc.intParse(u64, input.items[1][16..]) + 100000000000000;
    const L: u64 = aoc.intParse(u64, input.items[2][17..]);
    for (0..L) |l| {
        std.debug.print("{c}", .{char_at_index(@intCast(S+l-1), seed)});
    }
    std.debug.print("\n", .{});
    return 0;
}

//SSSSS122333444455555666666777777788888888999999999000000000011111111111222222222222
//abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc
//          ^                                                vvvvvvvv
//00000000001111111111222222222233333333334444444444555555555566666666667777777777
//01234567890123456789012345678901234567890123456789012345678901234567890123456789
