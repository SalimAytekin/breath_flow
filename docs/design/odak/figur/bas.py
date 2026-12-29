import bpy,addon_utils,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
try: bpy.ops.wm.read_userpref()
except Exception as e: print('pref',e)
addon_utils.extensions_refresh()
m=addon_utils.enable('bl_ext.user_default.mpfb',default_set=True); assert m
