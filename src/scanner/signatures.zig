const std = @import("std");

pub const Signature = struct {
    name: []const u8,
    pattern: ?[]const u8 = null,
    size_min: ?u64 = null,
    size_max: ?u64 = null,
    entropy_min: ?f32 = null,
    suspicious_strings: ?[]const []const u8 = null,
    weight: u8 = 100,
};

pub const SignatureDatabase = struct {
    allocator: std.mem.Allocator,
    signatures: std.ArrayList(Signature),

    pub fn init(allocator: std.mem.Allocator) !SignatureDatabase {
        var db = SignatureDatabase{
            .allocator = allocator,
            .signatures = std.ArrayList(Signature).init(allocator),
        };

        // Embedded known Claw family signatures (2026-03)
        try db.signatures.append(.{
            .name = "NullClaw-v1",
            .pattern = "NullClaw_MAGIC_678KB_ZIG",
            .size_min = 670_000,
            .size_max = 690_000,
            .entropy_min = 7.1,
            .weight = 100,
        });

        try db.signatures.append(.{
            .name = "ZeroClaw",
            .size_max = 150_000,
            .entropy_min = 7.4,
            .suspicious_strings = &[_][]const u8{ "vtable", "subagent", "ZigEP" },
            .weight = 90,
        });

        try db.signatures.append(.{
            .name = "PicoClaw",
            .size_max = 100_000,
            .entropy_min = 7.3,
            .suspicious_strings = &[_][]const u8{ "GPIO", "Landlock", "Firejail" },
            .weight = 85,
        });

        try db.signatures.append(.{
            .name = "GenericClaw",
            .entropy_min = 7.3,
            .size_max = 2 * 1024 * 1024,
            .suspicious_strings = &[_][]const u8{
                "agentic", "ollama", "gpt-oss", "ZigEP", "vtable", "subagent",
            },
            .weight = 70,
        });

        return db;
    }

    pub fn deinit(self: *SignatureDatabase) void {
        self.signatures.deinit();
    }

    pub fn match(self: *const SignatureDatabase, data: []const u8, file_size: u64) ?*const Signature {
        const entropy = calculate_entropy(data);

        for (self.signatures.items) |*sig| {
            var score: u32 = 0;

            // Pattern match (exact substring)
            if (sig.pattern) |pat| {
                if (std.mem.indexOf(u8, data, pat) != null) {
                    score += sig.weight;
                }
            }

            // Size range check
            if (sig.size_min) |min| {
                if (file_size >= min) score += sig.weight / 2;
            }
            if (sig.size_max) |max| {
                if (file_size <= max) score += sig.weight / 2;
            }

            // Entropy threshold
            if (sig.entropy_min) |emin| {
                if (entropy >= emin) score += sig.weight / 3;
            }

            // Suspicious strings
            if (sig.suspicious_strings) |strs| {
                for (strs) |s| {
                    if (std.mem.indexOf(u8, data, s) != null) {
                        score += sig.weight / 4;
                    }
                }
            }

            if (score >= 100) return sig;
        }

        return null;
    }
};

fn calculate_entropy(data: []const u8) f32 {
    if (data.len == 0) return 0;

    var count: [256]u64 = .{0} ** 256;
    for (data) |b| count[b] += 1;

    var entropy: f32 = 0;
    const len_f = @as(f32, @floatFromInt(data.len));

    for (count) |c| {
        if (c == 0) continue;
        const p = @as(f32, @floatFromInt(c)) / len_f;
        entropy -= p * std.math.log(f32, 2, p);
    }

    return entropy;
}