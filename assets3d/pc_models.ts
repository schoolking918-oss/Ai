import { box, cylinder, defineAsset, hex, merge } from '@developerz.ai/ts23d';

const black = hex('#171b22');
const dark = hex('#252d38');
const steel = hex('#56616e');
const silver = hex('#aeb8c4');
const cyan = hex('#25d9ed');
const glass = hex('#17394b');
const wood = hex('#8a5b35');
const rubber = hex('#111318');

const pcCase = defineAsset({
  name: 'build_an_ai_pc_case',
  kind: 'prop',
  description: 'Detailed mid-tower gaming PC case with tempered-glass side, front mesh, RGB fans, feet and ventilation.',
  license: 'CC0-1.0',
  budget: { triangles: [12000, 5000, 1200] },
  build(ctx) {
    const lod = ctx.lod;
    ctx.part('case_body', box({ size: [0.23, 0.46, 0.44], at: [0, 0, 0.22], color: black, strip: 'iron' }));
    ctx.part('glass_side', box({ size: [0.008, 0.405, 0.365], at: [0.12, 0, 0.245], color: glass, strip: 'glass' }), { surface: 'glass', connect: { as: 'rest', to: 'case_body', why: 'glass side panel is mounted to the case frame' } });
    ctx.part('front_bezel', box({ size: [0.025, 0.405, 0.39], at: [-0.119, 0, 0.22], color: dark, strip: 'iron' }), { connect: { as: 'rest', to: 'case_body', why: 'front bezel is fixed to the case' } });
    ctx.part('front_mesh', box({ size: [0.006, 0.32, 0.31], at: [-0.135, 0, 0.225], color: steel, strip: 'iron' }), { connect: { as: 'rest', to: 'front_bezel', why: 'mesh is mounted on the front bezel' } });
    const fanCount = lod === 2 ? 1 : 3;
    for (let i = 0; i < fanCount; i++) {
      const z = 0.105 + i * (0.23 / Math.max(1, fanCount - 1));
      ctx.part(`front_fan_${i}`, cylinder({ radius: 0.052, length: 0.012, segments: lod === 0 ? 24 : 10, axis: 'x', at: [-0.145, 0, z], color: cyan }), { connect: { as: 'rest', to: 'front_mesh', why: 'RGB fan is mounted behind the front mesh' } });
      if (lod === 0) ctx.part(`front_fan_hub_${i}`, cylinder({ radius: 0.014, length: 0.014, segments: 12, axis: 'x', at: [-0.153, 0, z], color: silver }), { connect: { as: 'rest', to: `front_fan_${i}`, why: 'fan hub is fixed to the fan' } });
    }
    ctx.part('top_vent', box({ size: [0.15, 0.34, 0.008], at: [0.015, 0, 0.444], color: steel, strip: 'iron' }), { connect: { as: 'rest', to: 'case_body', why: 'top ventilation panel is fixed to the case' } });
    for (let i = 0; i < 4 && lod === 0; i++) ctx.part(`top_slot_${i}`, box({ size: [0.11, 0.008, 0.004], at: [0.015, -0.12 + i * 0.08, 0.45], color: black, strip: 'iron' }), { connect: { as: 'rest', to: 'top_vent', why: 'vent slot is cut into the top panel' } });
    for (let i = 0; i < 4; i++) ctx.part(`case_foot_${i}`, box({ size: [0.06, 0.07, 0.025], at: [i < 2 ? -0.075 : 0.075, i % 2 ? -0.16 : 0.16, 0.012], color: rubber, strip: 'rubber' }), { connect: { as: 'rest', to: 'case_body', why: 'rubber foot is attached under the case' } });
    ctx.part('rear_io_panel', box({ size: [0.012, 0.28, 0.31], at: [0.122, 0, 0.22], color: steel, strip: 'iron' }), { connect: { as: 'rest', to: 'case_body', why: 'rear I/O panel is fixed to the case' } });
  },
});

const gpu = defineAsset({
  name: 'build_an_ai_gpu',
  kind: 'prop',
  description: 'Black triple-fan graphics card with finned heatsink, metal backplate, PCIe edge and cyan accents.',
  license: 'CC0-1.0',
  budget: { triangles: [9000, 3500, 900] },
  build(ctx) {
    const lod = ctx.lod;
    ctx.part('gpu_heatsink', box({ size: [0.29, 0.12, 0.035], at: [0, 0, 0.018], color: dark, strip: 'iron' }));
    ctx.part('gpu_backplate', box({ size: [0.29, 0.12, 0.006], at: [0, 0, 0.039], color: black, strip: 'iron' }), { connect: { as: 'rest', to: 'gpu_heatsink', why: 'backplate is screwed to heatsink' } });
    ctx.part('gpu_io_bracket', box({ size: [0.006, 0.115, 0.032], at: [-0.148, 0, 0.018], color: silver, strip: 'iron' }), { connect: { as: 'rest', to: 'gpu_heatsink', why: 'I/O bracket is fixed to card' } });
    const fans = lod === 2 ? 1 : 3;
    for (let i = 0; i < fans; i++) {
      const x = -0.085 + i * (0.17 / Math.max(1, fans - 1));
      ctx.part(`gpu_fan_${i}`, cylinder({ radius: 0.045, length: 0.008, segments: lod === 0 ? 24 : 10, axis: 'z', at: [x, 0, 0.044], color: black }), { connect: { as: 'rest', to: 'gpu_backplate', why: 'cooling fan is mounted to the card' } });
      if (lod === 0) ctx.part(`gpu_fan_ring_${i}`, cylinder({ radius: 0.047, length: 0.004, segments: 24, axis: 'z', at: [x, 0, 0.05], color: cyan }), { connect: { as: 'rest', to: `gpu_fan_${i}`, why: 'RGB ring surrounds fan' } });
    }
    ctx.part('pcie_connector', box({ size: [0.17, 0.012, 0.004], at: [0.035, 0.066, -0.002], color: hex('#c99a35'), strip: 'aluminium' }), { connect: { as: 'rest', to: 'gpu_heatsink', why: 'PCIe edge connector is part of the card' } });
    if (lod === 0) for (let i = 0; i < 9; i++) ctx.part(`heatsink_fin_${i}`, box({ size: [0.006, 0.105, 0.025], at: [-0.12 + i * 0.03, 0, 0.02], color: steel, strip: 'aluminium' }), { connect: { as: 'rest', to: 'gpu_heatsink', why: 'heatsink fin is bonded to the cooler' } });
  },
});

const monitor = defineAsset({
  name: 'build_an_ai_monitor',
  kind: 'prop',
  description: '27-inch widescreen monitor with slim bezel, luminous display, adjustable neck and weighted stand.',
  license: 'CC0-1.0',
  budget: { triangles: [5000, 2000, 500] },
  build(ctx) {
    const lod = ctx.lod;
    ctx.part('monitor_shell', box({ size: [0.035, 0.62, 0.36], at: [0, 0, 0.62], color: black, strip: 'iron' }));
    ctx.part('monitor_screen', box({ size: [0.006, 0.592, 0.332], at: [-0.02, 0, 0.625], color: hex('#123a55'), strip: 'glass' }), { surface: 'glass', connect: { as: 'rest', to: 'monitor_shell', why: 'display glass sits inside the monitor bezel' } });
    ctx.part('screen_glow', box({ size: [0.002, 0.54, 0.012], at: [-0.024, 0, 0.46], color: hex('#20bfe0'), strip: 'glass' }), { connect: { as: 'rest', to: 'monitor_screen', why: 'screen status glow is part of display' } });
    ctx.part('monitor_neck', box({ size: [0.025, 0.045, 0.16], at: [0.035, 0, 0.37], color: steel, strip: 'iron' }), { connect: { as: 'rest', to: 'monitor_shell', why: 'stand neck attaches to monitor rear' } });
    ctx.part('monitor_base', box({ size: [0.22, 0.28, 0.018], at: [0.04, 0, 0.285], color: black, strip: 'iron' }), { connect: { as: 'rest', to: 'monitor_neck', why: 'stand base attaches to neck' } });
    if (lod === 0) {
      ctx.part('monitor_logo', box({ size: [0.002, 0.045, 0.008], at: [-0.024, 0, 0.445], color: silver, strip: 'aluminium' }), { connect: { as: 'rest', to: 'monitor_shell', why: 'small logo is printed on bezel' } });
      ctx.part('monitor_camera', cylinder({ radius: 0.006, length: 0.008, segments: 12, axis: 'x', at: [-0.022, 0, 0.805], color: silver }), { connect: { as: 'rest', to: 'monitor_shell', why: 'webcam is embedded in top bezel' } });
    }
  },
});

const workbench = defineAsset({
  name: 'build_an_ai_workbench',
  kind: 'prop',
  description: 'Workshop computer assembly bench with thick worn timber top, steel legs, lower shelf and drawers.',
  license: 'CC0-1.0',
  budget: { triangles: [7000, 2800, 700] },
  build(ctx) {
    const lod = ctx.lod;
    ctx.part('bench_top', box({ size: [1.8, 0.82, 0.075], at: [0, 0, 0.86], color: wood, strip: 'wood_weathered' }));
    ctx.part('bench_frame_front', box({ size: [1.72, 0.045, 0.07], at: [0, -0.34, 0.79], color: steel, strip: 'iron' }), { connect: { as: 'rest', to: 'bench_top', why: 'front frame rail supports tabletop' } });
    ctx.part('bench_frame_back', box({ size: [1.72, 0.045, 0.07], at: [0, 0.34, 0.79], color: steel, strip: 'iron' }), { connect: { as: 'rest', to: 'bench_top', why: 'rear frame rail supports tabletop' } });
    for (let i = 0; i < 4; i++) {
      const x = i < 2 ? -0.82 : 0.82;
      const y = i % 2 ? 0.34 : -0.34;
      ctx.part(`bench_leg_${i}`, box({ size: [0.055, 0.055, 0.82], at: [x, y, 0.41], color: steel, strip: 'iron' }), { connect: { as: 'rest', to: 'bench_top', why: 'steel leg supports the tabletop' } });
    }
    ctx.part('lower_shelf', box({ size: [1.55, 0.58, 0.045], at: [0, 0, 0.29], color: wood, strip: 'wood' }), { connect: { as: 'rest', to: 'bench_leg_0', why: 'lower shelf rests on the frame' } });
    if (lod < 2) {
      ctx.part('drawer_bank', box({ size: [0.52, 0.34, 0.17], at: [-0.48, -0.15, 0.67], color: dark, strip: 'iron' }), { connect: { as: 'rest', to: 'bench_top', why: 'drawer cabinet is mounted under tabletop' } });
      for (let i = 0; i < (lod === 0 ? 3 : 1); i++) ctx.part(`drawer_front_${i}`, box({ size: [0.012, 0.29, 0.045], at: [-0.205, -0.15, 0.62 + i * 0.055], color: steel, strip: 'iron' }), { connect: { as: 'rest', to: 'drawer_bank', why: 'drawer front is attached to drawer cabinet' } });
    }
  },
});

export { pcCase, gpu, monitor, workbench };
