const std = @import("std");

pub const ScanResult = struct {
    threats_found: u32 = 0,
    files_scanned: u64 = 0,
};

pub fn scan_filesystem() !ScanResult {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var result = ScanResult{};

    // Fixed list of absolute Windows paths (no cwd / openDir calls needed for now)
    const scan_paths = [_][]const u8{
        "C:\\Windows\\Temp",
        "C:\\Users\\Public",
        "C:\\Users\\Administrator\\Downloads",
        "C:\\Users\\Administrator\\Desktop",
        "C:\\Users\\Administrator\\AppData\\Local\\Temp",
    };

    for (scan_paths) |base| {
        // Try to open directory (catch all errors)
        var dir = std.fs.openDir(base, .{ .iterate = true }) catch continue;
        defer dir.close();

        var iter = dir.iterate();
        while (try iter.next()) |entry| {
            result.files_scanned += 1;
            if (entry.kind != .file) continue;

            const full_path = try std.fs.path.join(allocator, &[_][]const u8{ base, entry.name });
            defer allocator.free(full_path);

            const stat = dir.statFile(entry.name) catch continue;
            if (stat.size > 5 * 1024 * 1024) continue; // skip large files

            if (try is_claw_like(allocator, full_path)) {
                result.threats_found += 1;
                std.debug.print("Threat detected: {s}\n", .{full_path});
            }
        }
    }

    return result;
}

fn is_claw_like(alloc: std.mem.Allocator, path: []const u8) !bool {
    _ = alloc; // suppress unused parameter warning
    _ = path;  // suppress unused parameter warning

    // Placeholder — implement real detection later
    return false;
}

fn calculate_entropy(data: []const u8) f32 {
    _ = data; // suppress unused parameter warning
    return 0.0; // placeholder
}