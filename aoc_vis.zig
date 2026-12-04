const std = @import("std");

const ID = u8;

const ObjectEvent = struct {
    id: u8, //Object ID. Associates many events to the same thing
    level: u8, //Usually the depth of a loop or something similarish
    data: []u8,
    bytes: u8,
};

const EventTag = enum {
    Object,
    Fence,
};

const Event = union(EventTag) {
    Object: ObjectEvent,
    Fence: void,
};

pub const Vis = struct {
    const Self = @This();
    enable: bool,
    alloc: std.mem.Allocator,
    events: std.ArrayList(Event),
    ids: std.StringHashMap(ID),
    next_id: ID,

    pub fn init(enable: bool, alloc: std.mem.Allocator) !Self {
        return .{
            .enable = enable,
            .alloc = alloc,
            .events = try std.ArrayList(Event).initCapacity(alloc, 8),
            .ids = std.StringHashMap(ID).init(alloc),
            .next_id = 0,
        };
    }

    pub fn deinit(self: *Self) void {
        for (self.events.items) |e| {
            switch (e) {
                .Fence => {},
                .Object => |obj| self.alloc.free(obj.data),
            }
        }
        self.events.deinit(self.alloc);
        self.ids.deinit();
    }

    pub fn fence(self: Self) void {
        if (!self.enable) return;
        self.events.append(self.alloc, .Fence);
    }

    fn get_id(self: *Self, tag: []const u8) ID {
        return self.ids.get(tag) orelse inc: {
            self.next_id += 1;
            break :inc self.next_id - 1;
        };
    }

    pub fn update_array(self: *Self, tag: []const u8, level: u8, bytes: comptime_int, T: type, data: []T) !void {
        if (!self.enable) return;
        const id = self.get_id(tag);

        const event: ObjectEvent = .{
            .id = id,
            .level = level,
            .data = try self.alloc.alloc(u8, data.len * bytes),
            .bytes = bytes,
        };
        const source: []u8 = @ptrCast(data);
        std.mem.copyForwards(u8, event.data, source);

        try self.events.append(self.alloc, .{ .Object = event });
    }

    pub fn update_scalar(self: *Self, tag: []const u8, level: u8, bytes: comptime_int, T: type, data: T) !void {
        if (!self.enable) return;
        const id = self.get_id(tag);
        const event: ObjectEvent = .{
            .id = id,
            .level = level,
            .data = try self.alloc.alloc(u8, bytes),
            .bytes = bytes,
        };
        const source: []u8 = @ptrCast(data);
        std.mem.copyForwards(u8, event.data, source);

        try self.events.append(self.alloc, .{ .Object = event });
    }

    pub fn print_events(self: *Self) void {
        for (self.events.items) |e| {
            switch (e) {
                .Fence => std.debug.print("Fence\n", .{}),
                .Object => |o| std.debug.print("Object {d} {d} {d} {X}\n", .{ o.id, o.level, o.bytes, o.data }),
            }
        }
    }
};
