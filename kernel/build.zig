const std = @import("std");

pub fn build(b: *std.Build) void {
    // No FP/SIMD in the kernel (yet): the CPU traps FP/SIMD access at EL1
    // until explicitly enabled, and the compiler can emit NEON instructions
    // for innocuous-looking code (array fills, buffer zeroing) that then
    // requires 16-byte-aligned stack slots we don't otherwise guarantee.
    // Disabling neon/fp-armv8 codegen entirely avoids that whole bug class.
    var disabled_features = std.Target.Cpu.Feature.Set.empty;
    disabled_features.addFeature(@intFromEnum(std.Target.aarch64.Feature.neon));
    disabled_features.addFeature(@intFromEnum(std.Target.aarch64.Feature.fp_armv8));

    const target = b.resolveTargetQuery(.{
        .cpu_arch = .aarch64,
        .os_tag = .freestanding,
        .abi = .none,
        .cpu_features_sub = disabled_features,
    });
    const optimize = b.standardOptimizeOption(.{});

    const kernel_module = b.createModule(.{
        .root_source_file = b.path("src/start.zig"),
        .target = target,
        .optimize = optimize,
    });

    const kernel = b.addExecutable(.{
        .name = "kernel.elf",
        .root_module = kernel_module,
    });
    kernel.setLinkerScript(b.path("linker.ld"));
    b.installArtifact(kernel);

    const run_cmd = b.addSystemCommand(&.{
        "qemu-system-aarch64",
        "-M",
        "virt",
        "-cpu",
        "cortex-a53",
        "-m",
        "128M", // must match RAM_SIZE in src/pmm.zig
        "-nographic",
        "-kernel",
    });
    run_cmd.addArtifactArg(kernel);

    const run_step = b.step("run", "Run the kernel in QEMU");
    run_step.dependOn(&run_cmd.step);
}
