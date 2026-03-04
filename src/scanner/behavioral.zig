const std = @import("std");

pub const BehavioralRule = struct {
    id: []const u8,
    description: []const u8,
    weight: u8,
    condition: fn (ctx: *const Context) bool,
};

pub const Context = struct {
    file_size_kb: u64,
    entropy: f32,
    has_high_priv: bool,
    suspicious_imports: u32,
    process_count_similar: u32,
    // ... extend as needed
};

pub fn evaluate_behavioral(ctx: *const Context) u32 {
    const rules = [_]BehavioralRule{
        .{
            .id = "B001",
            .description = "Tiny high-entropy binary with Zig-like behavior",
            .weight = 85,
            .condition = tiny_high_entropy_zig,
        },
        .{
            .id = "B002",
            .description = "Local LLM dropper pattern detected",
            .weight = 95,
            .condition = llm_dropper_pattern,
        },
        .{
            .id = "B003",
            .description = "Unusual GPIO / hardware access from small binary",
            .weight = 80,
            .condition = pico_style_hardware_access,
        },
        .{
            .id = "B004",
            .description = "Multiple suspicious strings in small executable",
            .weight = 70,
            .condition = multiple_suspicious_strings,
        },
    };

    var score: u32 = 0;

    for (rules) |rule| {
        if (rule.condition(ctx)) {
            score += rule.weight;
        }
    }

    return score;
}

// Example condition implementations (real versions would be more sophisticated)

fn tiny_high_entropy_zig(ctx: *const Context) bool {
    return ctx.file_size_kb < 2048 and
           ctx.entropy > 7.2 and
           ctx.suspicious_imports > 3;
}

fn llm_dropper_pattern(_: *const Context) bool {
    // In real version: look for Ollama / gpt-oss / local model references
    // Here: placeholder
    return false;
}

fn pico_style_hardware_access(_: *const Context) bool {
    // Placeholder — would check for syscalls like ioctl, ioperm, etc.
    return false;
}

fn multiple_suspicious_strings(ctx: *const Context) bool {
    // Placeholder
    return ctx.suspicious_imports > 5;
}