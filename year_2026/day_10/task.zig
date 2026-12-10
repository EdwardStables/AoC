const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

const GridType = enum {
    Robot,
    Wall,
    Floor,
    Shelter,
    Dist,
};

const GridEntry = union(GridType) {
    Robot: void,
    Wall: void,
    Floor: void,
    Shelter: void,
    Dist: u16
};

fn solve_robot(alloc: Allocator, points: *std.ArrayList(aoc.Vec2(usize)), grid: []GridEntry, w: usize, h: usize) !u32 {
    var closest: ?u32 = null;
    while (points.items.len > 0) {
        const front = points.pop().?;
        const current_distance = switch(grid[front.y*w+front.x]) {
            .Dist => |d| d,
            .Robot => 0,
            .Wall => unreachable,
            .Shelter => unreachable,
            .Floor => unreachable,
        };

        var trials: [4]?aoc.Vec2(usize) = .{null, null, null, null};
        if (front.x > 0)   trials[0] = .{.x = front.x-1, .y = front.y};
        if (front.x < w-1) trials[1] = .{.x = front.x+1, .y = front.y};
        if (front.y > 0)   trials[2] = .{.x = front.x, .y = front.y-1};
        if (front.y < h-1) trials[3] = .{.x = front.x, .y = front.y+1};

        for (trials) |t| {
            if (t) |tp| {
                switch(grid[tp.y*w+tp.x]) {
                    .Wall => continue,
                    .Dist => |d| {
                        if (d > current_distance + 1) {
                            grid[tp.y*w+tp.x] = .{ .Dist = current_distance + 1};
                            try points.append(alloc, .{.x = tp.x, .y = tp.y});
                        }
                    },
                    .Robot => continue, //maybe
                    .Shelter => {
                        if (closest == null or current_distance + 1 < closest.?) {
                            closest = current_distance + 1;
                        }
                    },
                    .Floor => {
                        grid[tp.y*w+tp.x] = .{ .Dist = current_distance + 1};
                        try points.append(alloc, .{.x = tp.x, .y = tp.y});
                    }
                }
            }
        }
    }

    return closest orelse unreachable;
}

fn solve_grid(alloc: Allocator, grid: [][]const u8) !u32 {
    const w = grid[0].len;
    const h = grid.len;
    var new_grid = try alloc.alloc(GridEntry, w * h); defer alloc.free(new_grid);
    var path = try std.ArrayList(aoc.Vec2(usize)).initCapacity(alloc, 8); defer path.deinit(alloc);
    var total: u32 = 0;

    for (1..grid.len-1) |y| {
        for (1..grid[0].len-1) |x| {
            if (grid[y][x] != '@') continue;
            std.debug.assert(path.items.len == 0);
            try path.append(alloc, .{ .x = x, .y = y});

            for (0..h) |yg| {
                for (0..w) |xg| {
                    new_grid[yg*w+xg] = switch(grid[yg][xg]) {
                        '#' => .{.Wall={}},
                        '.' => .{.Floor={}},
                        '@' => .{.Robot={}},
                        'S' => .{.Shelter={}},
                        else => unreachable,
                    };
                }
            }

            const val = try solve_robot(alloc, &path, new_grid, w, h);
            total += val;
        }
    }

    return total;
}

pub fn task1(io: *aoc.IO) aoc.TaskErrors!void {
    var total: u64 = 1;

    var start: usize = 0;
    for (io.input.items, 0..) |line, end| {
        if (line.len == 0) {
            total *= try solve_grid(io.alloc, io.input.items[start..end]);
            start = end + 1;
        }
    }
    total *= try solve_grid(io.alloc, io.input.items[start..]);

    io.write_output(u64, total);
}

pub fn task2(io: *aoc.IO) aoc.TaskErrors!void {
    _ = io;
}
