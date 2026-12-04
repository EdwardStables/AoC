const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

fn barcode_len(code: [8]u8) u8 {
    var start: u8 = 0;
    var end: u8 = 7;

    while (code[start] == '?' and start < 7) {
        start += 1;
    }
    while (code[end] == '?' and end > start) {
        end -= 1;
    }

    const limit = end-start+1;
    if (limit == 1) return 1;

    var window_size: u8 = 1;
    while (window_size < limit) {
        var window: [8]u8 = undefined;
        for (0..window_size) |wi| {
            window[wi] = code[start+wi];
        }

        var window_index: u8 = 0;
        var success = true;
        for(start..end+1) |test_index| {
            if (code[test_index] != '?' and window[window_index] == '?') {
                window[window_index] = code[test_index];
            }
            if (code[test_index] != '?' and code[test_index] != window[window_index]) {
                success = false;
                break;
            }
            window_index = (window_index + 1) % window_size;
        }

        if (success) break;
        window_size += 1;
    }

    return window_size;
}

pub fn task1(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var instrs: i64 = 0;
    for (input.items) |line| {
        var barcode: [8]u8 = undefined;
        for (0..8) |i| {
            if (i < line.len) {
                barcode[i] = line[i];
            } else {
                barcode[i] = '?';
            }
        }
        const l = barcode_len(barcode);
        //std.debug.print("{s} {d}\n", .{line, l});
        instrs += @intCast(l);
    }
    return instrs;
}

pub fn task2(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
    var code: [4000*8]u8 = undefined;
    var length: u16 = 0;
    for (input.items) |line| {
        for (line) |char| {
            code[length] = char;
            length += 1;
        }
    }
    var window_size: u16 = 1;
    while (true) {
        var window: [4000*8]u8 = undefined;
        for (0..window_size) |wi| {
            window[wi] = code[wi];
        }

        var window_index: u16 = 0;
        var success = true;
        for(0..length) |test_index| {
            if (code[test_index] != '?' and window[window_index] == '?') {
                window[window_index] = code[test_index];
            }
            if (code[test_index] != '?' and code[test_index] != window[window_index]) {
                success = false;
                break;
            }
            window_index = (window_index + 1) % window_size;
        }

        if (success) break;
        window_size += 1;
    }

    return window_size;
}

//slower but neater
//pub fn task2(_: Allocator, input: *std.ArrayList([]const u8)) aoc.TaskErrors!i64 {
//    var window_size: u16 = 1;
//    var window: [4000*8]u8 = undefined;
//    while (true) {
//        var li: usize = 0;
//        var ci: usize = 0;
//        for (0..window_size) |wi| {
//            window[wi] = input.items[li][ci];
//            ci += 1;
//            if (ci >= input.items[li].len) {
//                ci = 0;
//                li += 1;
//            }
//        }
//
//        var window_index: u16 = 0;
//        var success = true;
//        li = 0;
//        ci = 0;
//        while (true) {
//            const code_char = input.items[li][ci];
//            if (code_char != '?' and window[window_index] == '?') {
//                window[window_index] = code_char;
//            }
//            if (code_char != '?' and code_char != window[window_index]) {
//                success = false;
//                break;
//            }
//            window_index = (window_index + 1) % window_size;
//
//            ci += 1;
//            if (ci >= input.items[li].len) {
//                ci = 0;
//                li += 1;
//            }
//            if (li >= input.items.len) break;
//        }
//
//        if (success) break;
//        window_size += 1;
//    }
//
//    return window_size;
//}