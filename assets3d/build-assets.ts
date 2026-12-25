import { compile, toGlb } from '@developerz.ai/ts23d';
import { pcCase, gpu, monitor, workbench } from './pc_models.ts';

const assets = [pcCase, gpu, monitor, workbench];
for (const recipe of assets) {
  const compiled = compile(recipe, { lod: 0 });
  const bytes = toGlb(compiled);
  const output = `godot/assets/models/${recipe.name}.glb`;
  await Bun.write(output, bytes);
  console.log(`Generated ${output} (${bytes.byteLength} bytes)`);
}
