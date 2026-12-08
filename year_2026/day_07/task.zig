const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

const LineType = enum {
    At,
    Rel,
    Bet,
    Step,
};

const Rule = struct {
    name: []const u8,
    line_type: LineType,
    x: ?i32 = null,
    y: ?i32 = null,
    rel1: ?[]const u8 = null,
    rel2: ?[]const u8 = null,
    valid: bool = true,
};

fn split_coord(coord: []const u8) aoc.Vec2(i32) {
    for (0.., coord) |i, c| {
        if (c == ',') {
            return .{.x=aoc.intParseSigned(i32, coord[0..i]),.y=aoc.intParseSigned(i32, coord[i+1..])};
        }
    }
    unreachable;
}

fn parse_line(input: []const u8) Rule {
    var it = std.mem.tokenizeScalar(u8, input, ' ');
    const name = it.next().?; //Name
    _ = it.next(); //is
    const decider = it.next().?;
    switch(decider[0]) {
        'a' => {
            const coord = split_coord(it.next().?);
            return .{.line_type=.At, .name = name, .x = coord.x, .y = coord.y,};
        },
        'b' => {
            const rel1 = it.next().?;
            _ = it.next();
            const rel2 = it.next().?;
            return .{.line_type=.Bet, .name = name, .rel1 = rel1, .rel2 = rel2};
        },
        else => {
            const coord = split_coord(decider);
            _ = it.next();
            const rel1 = it.next().?;
            return .{.line_type=.Rel, .name = name, .x = coord.x, .y = coord.y,.rel1=rel1};
        }
    }
}

fn evaluate(rules: std.StringHashMap(Rule), values: *std.StringHashMap(aoc.Vec2(i32)), target: []const u8) !aoc.Vec2(i32) {
    if (values.get(target)) |v| {
        return v;
    }

    const r = rules.get(target) orelse unreachable;
    switch (r.line_type) {
        .At => try values.put(target, .{ .x = r.x.?, .y=r.y.?}),
        .Bet => {
            const p1 = try evaluate(rules, values, r.rel1.?);
            const p2 = try evaluate(rules, values, r.rel2.?);
            try values.put(target, .{ .x = @divFloor(p1.x + p2.x, 2), .y = @divFloor(p1.y + p2.y, 2)});
        },
        .Rel => {
            const p1 = try evaluate(rules, values, r.rel1.?);
            try values.put(target, .{ .x = p1.x + r.x.?, .y = p1.y + r.y.?});
        },
        .Step => unreachable,
    }

    return values.get(target) orelse unreachable;
}

pub fn task1(io: *aoc.IO) aoc.TaskErrors!void {
    var rules = std.StringHashMap(Rule).init(io.alloc); defer rules.deinit();
    var results = std.StringHashMap(aoc.Vec2(i32)).init(io.alloc); defer results.deinit();

    for (io.input.items) |line| {
        const l = parse_line(line);
        try rules.put(l.name, l);
    }

    const target: []const u8 = "SHOVEL";
    const pos = try evaluate(rules, &results, target);
    var mbuf: [100]u8 = undefined;
    const str = try std.mem.print(&mbuf, "{d},{d}", .{pos.x, pos.y});
    io.write_output_string(str);
}

fn parse_line_many(rules: *std.ArrayList(Rule), alloc: std.mem.Allocator, input: []const u8) !void {
    var it = std.mem.tokenizeScalar(u8, input, ' ');
    const name = it.next().?; //Name
    _ = it.next(); //is
    
    const decider = it.next().?;
    switch(decider[0]) {
        'a' => {
            const coord = split_coord(it.next().?);
            try rules.append(alloc, .{.line_type=.At, .name = name, .x = coord.x, .y = coord.y,});
        },
        'b' => {
            const rel1 = it.next().?;
            _ = it.next();
            const rel2 = it.next().?;
            try rules.append(alloc, .{.line_type=.Bet, .name = name, .rel1 = rel1, .rel2 = rel2});
            try rules.append(alloc, .{.line_type = .Step, .name = rel1, .rel1 = rel2, .rel2 = name});
            try rules.append(alloc, .{.line_type = .Step, .name = rel2, .rel1 = rel1, .rel2 = name});
        },
        else => {
            const coord = split_coord(decider);
            _ = it.next();
            const rel1 = it.next().?;
            try rules.append(alloc, .{.line_type=.Rel, .name = name, .x = coord.x, .y = coord.y, .rel1=rel1});
            try rules.append(alloc, .{.line_type=.Rel, .name = rel1, .x = -coord.x, .y = -coord.y, .rel1=name});
        }
    }
}

fn evaluate_list(rules: std.ArrayList(Rule), values: *std.StringHashMap(?aoc.Vec2(i32))) !void {
    for (rules.items) |r| {
        try values.put(r.name, null);
    }

    var changed = true;
    while (changed) {

        var remaining:u32 = 0;
        var it = values.keyIterator();
        while (it.next()) |v| {
            if (values.get(v.*)) |vo| {
                if (vo == null)
                    remaining += 1;
            }
        }
        //std.debug.print("{d}\n", .{remaining});


        changed = false;
        for (rules.items) |r| {
            if (values.get(r.name)) |v| {
                if (v != null) continue;
            }

            switch (r.line_type) {
                .At => {
                    changed = true;
                    try values.put(r.name, .{ .x = r.x.?, .y=r.y.?});
                },
                .Bet => {
                    const p1 = values.get(r.rel1.?).? orelse continue;
                    const p2 = values.get(r.rel2.?).? orelse continue;
                    try values.put(r.name, .{ .x = @divFloor(p1.x + p2.x, 2), .y = @divFloor(p1.y + p2.y, 2)});
                    changed = true;
                },
                .Rel => {
                    const p1 = values.get(r.rel1.?).? orelse continue;
                    try values.put(r.name, .{ .x = p1.x + r.x.?, .y = p1.y + r.y.?});
                    changed = true;
                },
                .Step => {
                    const p1 = values.get(r.rel1.?).? orelse continue;
                    const p2 = values.get(r.rel2.?).? orelse continue;
                    const diff = p2.subVec(p1);
                    const p3 = p2.addVec(diff);
                    try values.put(r.name, .{.x = p3.x, .y = p3.y});
                    changed = true;
                }
            }
        }
    }

    var it = values.keyIterator();
    while (it.next()) |v| {
        if (values.get(v.*)) |vo| {
            if (vo == null){}
                //std.debug.print("{s}\n", .{v.*});
        }
    }
}

pub fn task2(io: *aoc.IO) aoc.TaskErrors!void {
    var rules = try std.ArrayList(Rule).initCapacity(io.alloc, io.input.items.len); defer rules.deinit(io.alloc);
    var results = std.StringHashMap(?aoc.Vec2(i32)).init(io.alloc); defer results.deinit();

    for (io.input.items) |line| {
        try parse_line_many(&rules, io.alloc, line);
    }

    try evaluate_list(rules, &results);

    var it = results.keyIterator();
    while (it.next()) |v| {
        if (results.get(v.*)) |vo| {
            if (vo != null){}
                //std.debug.print("{s} {d},{d}\n", .{v.*, vo.?.x, vo.?.y});
        }
    }
//    const pos = (results.get("X") orelse unreachable).?;
//    std.debug.print("{d},{d}\n", .{pos.x, pos.y});
}
