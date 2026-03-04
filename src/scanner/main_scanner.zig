const std = @import("std");
const fs_scan = @import("filesystem.zig");
const mem_scan = @import("memory.zig");
const sig_db = @import("signatures.zig");
const behavioral = @import("behavioral.zig");
const quarantine = @import("quarantine.zig");
const license = @import("../license/validator.zig");

pub const ScanOptions = struct {
    full_memory_scan: bool = false,
    deep_behavioral: bool = true,
    auto_quarantine: bool = true,
    verbose: bool = false,
};

pub const ScanReport = struct {
    total_files_scanned: u64 = 0,
    total_threats_found: u32 = 0,
    signature_hits: u32 = 0,
    behavioral_hits: u32 = 0,
    memory_hits: u32 = 0,
    quarantined_items: u32 = 0,
    scan_duration_ms: u64 = 0,
    threats: std.ArrayList(ThreatEntry),

    pub fn deinit(self: *ScanReport) void {
        self.threats.deinit();
    }
};

pub const ThreatEntry = struct {
    path_or_pid: []const u8,
    threat_type: []const u8,
    name: []const u8,
    score: u32,
    timestamp: i64,
};

pub fn run_full_scan(allocator: std.mem.Allocator, options: ScanOptions) !ScanReport {
    try license.validate();

    var timer = try std.time.Timer.start();
    var report = ScanReport{
        .threats = std.ArrayList(ThreatEntry).init(allocator),
    };
    defer report.deinit(); // caller must call deinit() after use

    // Initialize signature database
    var sig_database = try sig_db.SignatureDatabase.init(allocator);
    defer sig_database.deinit();

    // Filesystem scan
    const fs_result = try fs_scan.scan_filesystem();
    report.total_files_scanned += fs_result.files_scanned;

    // Memory scan (privileged - optional)
    var mem_result: u32 = 0;
    if (options.full_memory_scan) {
        mem_result = try mem_scan.scan_memory();
    }
    report.memory_hits = mem_result;

    // Behavioral evaluation (placeholder context - in real version collect real metrics)
    const behavioral_ctx = behavioral.Context{
        .file_size_kb = 0, // would be averaged or per-file
        .entropy = 0,
        .has_high_priv = false,
        .suspicious_imports = 0,
        .process_count_similar = 0,
    };
    const behavioral_score = behavioral.evaluate_behavioral(&behavioral_ctx);

    // Aggregate & report threats (simplified - real version would collect per-file results)
    if (fs_result.threats_found > 0 or behavioral_score > 100 or mem_result > 0) {
        try report.threats.append(.{
            .path_or_pid = "system-wide",
            .threat_type = "mixed",
            .name = "Claw-family variant(s)",
            .score = behavioral_score + mem_result * 50,
            .timestamp = std.time.timestamp(),
        });

        report.signature_hits = fs_result.threats_found;
        report.behavioral_hits = @intCast(u32, @min(behavioral_score / 20, 100));
        report.total_threats_found = report.signature_hits + report.behavioral_hits + report.memory_hits;

        if (options.auto_quarantine) {
            // Example quarantine - in real version loop over detected paths
            try quarantine.quarantine_file(allocator, "/tmp/suspicious_claw.bin");
            report.quarantined_items += 1;
        }
    }

    report.scan_duration_ms = @intCast(timer.read() / std.time.ns_per_ms);

    if (options.verbose) {
        std.debug.print(
            \\CYBERDUDEBIVASH ClawHunter™ Scan Report
            ────────────────────────────────────────
            Files scanned:     {d}
            Threats found:     {d}
            Signature hits:    {d}
            Behavioral score:  {d}
            Memory hits:       {d}
            Quarantined:       {d}
            Duration:          {d} ms
            \\
        , .{
            report.total_files_scanned,
            report.total_threats_found,
            report.signature_hits,
            behavioral_score,
            report.memory_hits,
            report.quarantined_items,
            report.scan_duration_ms,
        });
    }

    return report;
}