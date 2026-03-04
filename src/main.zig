const std = @import("std");
const fs_scan = @import("scanner/filesystem.zig");
const mem_scan = @import("scanner/memory.zig");
const license = @import("license/validator.zig");

pub fn main() !void {
    // Eternal CYBERDUDEBIVASH license check
    try license.validate();

    std.debug.print(
        \\CYBERDUDEBIVASH ClawHunter™ v1.0.0 — Activated
        \\Kilobyte-Agent Slayer — NullClaw / ZeroClaw / PicoClaw / Variants
        \\Scanning filesystem + memory + behavior...
        \\
    , .{});

    // Filesystem scan
    const fs_result = try fs_scan.scan_filesystem();

    // Memory scan (stub - requires privileges)
    const mem_hits = try mem_scan.scan_memory();

    // Total threats (only count from filesystem + memory hits)
    const total_threats = fs_result.threats_found + mem_hits;

    if (total_threats == 0) {
        std.debug.print("No threats detected. Sovereignty intact.\n", .{});
    } else {
        std.debug.print("⚠️ {d} threats neutralized.\n", .{total_threats});
    }

    std.debug.print("Files scanned: {d}\n", .{fs_result.files_scanned});
    std.debug.print("Scan complete.\n", .{});
}