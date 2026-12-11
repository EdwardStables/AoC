const std = @import("std");
const aoc = @import("../../aoc_util.zig");
const Allocator = std.mem.Allocator;

pub fn task1(io: *aoc.IO) aoc.TaskErrors!void {
    var acc: i64 = 2026;
    for (io.input.items) |instr| {
        var it = std.mem.tokenizeScalar(u8, instr, ' ');
        _ = it.next();
        _ = it.next();

        const term3 = it.next().?;
        if (term3[0] == 'a') {
            _ = it.next(); //+
            const val = aoc.intParseSigned(i64, it.next().?);
            if (it.next()) |_| {
                _ = it.next(); //acc
                const lt = it.next().?[0] == '<';
                const comp = aoc.intParseSigned(i64, it.next().?);
                if (lt and acc < comp or !lt and acc > comp) {
                    acc += val;
                }
            } else {
                acc += val;
            }
        } else {
            const val = aoc.intParseSigned(i64, term3);
            _ = it.next(); //-
            _ = it.next(); //acc
            if (it.next()) |_| {
                _ = it.next(); //acc
                const lt = it.next().?[0] == '<';
                const comp = aoc.intParseSigned(i64, it.next().?);
                if (lt and acc < comp or !lt and acc > comp) {
                    acc = val - acc;
                }
            } else {
                acc = val - acc;
            }
        }
    }

    io.write_output(i64, acc);
}

pub fn task2(io: *aoc.IO) aoc.TaskErrors!void {
    var starts = std.AutoHashMap(i64, void).init(io.alloc); defer starts.deinit();
    const Eval = struct { value: i64, index: i16};
    var evaluations = try std.ArrayList(Eval).initCapacity(io.alloc, 8);
    defer evaluations.deinit(io.alloc);

    try evaluations.append(io.alloc, .{ .index = @intCast(io.input.items.len-1), .value = 2026});

    while (evaluations.items.len > 0) {
        const eval = evaluations.pop().?;
        const index = eval.index;
        const acc = eval.value;
        std.debug.print("{d} {d}\n", .{evaluations.items.len, index});

        const instr = io.input.items[@intCast(index)];
        var it = std.mem.tokenizeScalar(u8, instr, ' ');
        _ = it.next();
        _ = it.next();

        //acc' = acc + X --> acc = acc' - X
        //acc' = acc + X if acc > Y --> acc = acc' - X if (acc'-X > Y)
        //acc' = X - acc
        //acc' = X - acc if acc > Y

        var nv1:?Eval = null;
        var nv2:?Eval = null;

        const term3 = it.next().?;
        if (term3[0] == 'a') {
            _ = it.next(); //+
            const val = aoc.intParseSigned(i64, it.next().?);
            if (it.next()) |_| {
                _ = it.next(); //acc
                const lt = it.next().?[0] == '<';
                const comp = aoc.intParseSigned(i64, it.next().?);

                if (lt and acc-val < comp or !lt and acc-val > comp)
                    nv1 = .{ .index = index-1, .value = acc - val };
                if (lt and acc >= comp or !lt and acc <= comp)
                    nv2 = .{ .index = index-1, .value = acc };

            } else {
                nv1 = .{ .index = index-1, .value = acc - val };
            }
        } else {
            const val = aoc.intParseSigned(i64, term3);
            _ = it.next(); //-
            _ = it.next(); //acc
            if (it.next()) |_| {
                _ = it.next(); //acc
                const lt = it.next().?[0] == '<';
                const comp = aoc.intParseSigned(i64, it.next().?);
                if (lt and val-acc < comp or !lt and val-acc > comp)
                    nv1 = .{ .index = index-1, .value = val - acc };
                if (lt and acc >= comp or !lt and acc <= comp)
                    nv2 = .{ .index = index-1, .value = acc };
            } else {
                nv1 = .{ .index = index-1, .value = val - acc };
            }
        }

        if (nv1) |nv| {
            if (nv.index >= 0) {
                try evaluations.append(io.alloc, nv);
            } else {
                try starts.put(nv.value, {});
            }
        }
        if (nv2) |nv| {
            if (nv.index >= 0) {
                try evaluations.append(io.alloc, nv);
            } else {
                try starts.put(nv.value, {});
            }
        }
    }

    //var it = starts.keyIterator();
    //while (it.next()) |k| {
    //    std.debug.print("{d}\n", .{k.*});
    //}

    io.write_output(usize, starts.count());
}
