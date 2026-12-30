# heykel.py <human_base_meshes_bundle.blend>: gerçekçi kadın heykelini ve gözlerini ayrı dosyaya alır (blenderkafa/kadin_h.blend)
import bpy,sys
bpy.ops.wm.open_mainfile(filepath=sys.argv[1]); n='GEO-body_female_realistic'; o=bpy.data.objects[n]
for l in (2,3):
    for m in o.modifiers:
        if m.type=='MULTIRES': m.levels=m.render_levels=m.sculpt_levels=l
    bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get(); me=bpy.data.meshes.new_from_object(o.evaluated_get(dg),depsgraph=dg); bpy.data.objects.new(f'kadin_h{l}',me)
M=o.matrix_world.copy(); G=[]
for s in 'LR':
    x=bpy.data.objects[f'{n}.eye.{s}']; me=x.data.copy(); me.transform(M.inverted()@x.matrix_world); G.append(bpy.data.objects.new('goz_'+s,me))
bpy.data.libraries.write('blenderkafa/kadin_h.blend',{bpy.data.objects['kadin_h2'],bpy.data.objects['kadin_h3'],*G})
