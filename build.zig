const std = @import("std");

pub fn build(b: *std.Build) void {
    const exe = b.addExecutable("cyberdudebivash-clawhunter", "src/main.zig");

    exe.setReleaseSmall();
    exe.strip = true;

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    const run_step = b.step("run", "Run ClawHunter");
    run_step.dependOn(&run_cmd.step);
}