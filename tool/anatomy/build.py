"""Kas haritasının kaynağı: gövde çizgisi uygulamanın kendi bölge görsellerinden
izlenir, kaslar aşağıda elle tanımlıdır (yarım beden; x = orta çizgiden uzaklık).

python tool/anatomy/build.py [önizleme.png]   → lib/evenly/progress/anatomy_shapes.dart
"""
import sys, numpy as np
from PIL import Image, ImageDraw
from skimage import measure

# (kas, noktalar). Kas adı uygulamadaki `muscles` anahtarıdır; '-' yalnız süs.
FRONT = [
 ('upper_back', [(21,126),(24,138),(40,147),(56,150),(44,142),(30,134)]),
 ('front_delts', [(57,153),(70,152),(78,166),(81,192),(78,213),(69,199),(61,182)]),
 ('side_delts', [(74,152),(86,162),(93,184),(93,208),(85,223),(82,206),(83,184),(80,166)]),
 ('chest', [(2.5,163),(18,156),(40,155),(53,159),(58,178),(66,199),(59,213),(42,222),(20,220),(2.5,211)]),
 ('biceps', [(68,205),(77,216),(86,230),(89,252),(86,272),(78,277),(71,263),(65,242),(62,222)]),
 ('biceps', [(89,226),(96,238),(100,262),(98,276),(91,279),(92,256),(91,240)]),
 ('forearms', [(92,285),(101,279),(112,295),(118,320),(121,346),(114,349),(104,326),(95,306)]),
 ('forearms', [(80,287),(89,288),(97,310),(108,337),(118,362),(114,374),(104,358),(90,328),(80,304)]),
 ('abs', [(2,229),(17,227),(22,232),(22,247),(18,250),(2,250)]),
 ('abs', [(2,254),(19,254),(23,258),(23,271),(19,275),(2,275)]),
 ('abs', [(2,279),(19,279),(23,283),(23,297),(19,301),(2,301)]),
 ('abs', [(2,305),(20,305),(24,312),(23,332),(16,356),(6,378),(2,380)]),
 ('obliques', [(28,233),(42,228),(54,226),(54,246),(50,268),(50,288),(53,312),(57,328),(44,338),(31,333),(28,308),(27,268)]),
 ('hip_flexors', [(55,340),(61,352),(66,382),(63,404),(55,388),(46,366),(38,347)]),
 ('adductors', [(5,398),(14,384),(24,396),(27,428),(24,456),(15,484),(10,470),(7,432)]),
 ('quads', [(34,372),(43,382),(50,412),(50,450),(45,492),(38,516),(31,500),(28,458),(29,410)]),
 ('quads', [(53,398),(61,408),(65,438),(60,474),(53,508),(47,526),(43,512),(50,474),(54,436)]),
 ('quads', [(25,466),(28,500),(35,520),(35,535),(27,543),(16,532),(11,508),(17,490)]),
 ('-', [(29,546),(43,546),(46,557),(40,569),(32,568),(27,557)]),
 ('-', [(38,577),(47,584),(50,614),(45,656),(40,690),(36,656),(34,612)]),
 ('calves', [(17,572),(25,578),(30,606),(31,644),(27,674),(22,646),(16,608)]),
 ('calves', [(52,583),(59,590),(57,620),(50,656),(48,646),(52,616)]),
]
BACK = [
 ('upper_back', [(1.5,112),(14,117),(20,136),(40,150),(66,160),(56,171),(36,180),(24,202),(10,238),(1.5,264)]),
 ('upper_back', [(42,181),(58,175),(71,184),(74,200),(66,215),(50,213),(36,207),(31,199)]),
 ('rear_delts', [(63,163),(76,160),(88,169),(94,190),(93,214),(85,206),(77,188),(67,175)]),
 ('side_delts', [(91,168),(98,180),(102,200),(101,220),(96,222),(97,200)]),
 ('triceps', [(72,222),(80,211),(88,228),(89,258),(83,283),(75,274),(68,250)]),
 ('triceps', [(92,226),(100,226),(105,248),(106,270),(98,278),(93,264),(91,244)]),
 ('forearms', [(80,290),(91,288),(100,308),(110,338),(116,366),(108,350),(92,322),(80,304)]),
 ('forearms', [(95,286),(106,283),(116,302),(121,328),(124,356),(119,364),(112,336),(103,308)]),
 ('lats', [(48,219),(60,220),(63,238),(59,264),(53,288),(42,302),(27,313),(14,300),(8,276),(14,244),(27,212)]),
 ('lower_back', [(1.5,272),(8,288),(14,306),(24,320),(22,344),(12,356),(1.5,362)]),
 ('obliques', [(48,304),(54,311),(58,334),(51,345),(38,343),(28,332),(32,318)]),
 ('glute_med', [(27,349),(44,348),(60,349),(66,368),(66,382),(52,376),(38,366),(26,361)]),
 ('glutes', [(2.5,366),(20,364),(38,372),(56,384),(68,396),(68,420),(52,436),(28,434),(9,424),(2.5,404)]),
 ('hamstrings', [(41,444),(55,441),(66,434),(64,470),(57,508),(51,546),(45,548),(41,512),(39,476)]),
 ('hamstrings', [(9,434),(22,441),(36,446),(36,480),(35,515),(27,550),(19,546),(13,508),(9,472)]),
 ('calves', [(21,570),(32,565),(38,580),(39,614),(35,644),(27,642),(20,616),(17,592)]),
 ('calves', [(43,567),(54,563),(62,582),(63,604),(57,634),(47,645),(42,620),(41,590)]),
 ('calves', [(31,654),(42,651),(52,650),(48,680),(43,706),(37,706),(32,682)]),
]

def outline(name):
    im = np.asarray(Image.open(f'assets/evenly/regions/{name}.webp').convert('RGB')).astype(float)
    m = im.sum(2) > 330
    c = max(measure.find_contours(m.astype(float), 0.5), key=len)
    c = measure.approximate_polygon(c, 0.55)
    return [(round(x - 400, 1), round(y, 1)) for y, x in c[:-1]]

def spline(p, n=10):
    out = []
    k = len(p)
    for i in range(k):
        a, b, c, d = (np.array(p[(i + j - 1) % k], float) for j in range(4))
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(tuple(0.5 * (2*b + (c-a)*t + (2*a-5*b+4*c-d)*t*t + (3*b-a-3*c+d)*t**3)))
    return out

def preview(path):
    k, W = 3, 330
    out = Image.new('RGB', (W*k*3, 750*k), (18, 30, 24))
    sides = [(outline('full_body'), FRONT, set()), (outline('upper_back'), BACK, set()), (outline('full_body'), FRONT, {'chest','biceps','quads'})]
    for s, (body, mus, on) in enumerate(sides):
        d = ImageDraw.Draw(out); cx = W*k*s + W*k//2
        f = lambda q, m=1: [(cx + m*x*k, (y-15)*k) for x, y in q]
        d.polygon(f(body), fill=(44, 62, 53))
        for name, p in mus:
            col = (150, 214, 174) if name in on else ((58, 78, 68) if name == '-' else (82, 106, 93))
            for m in (1, -1): d.polygon(f(spline(p), m), fill=col)
    out.resize((out.width//2, out.height//2), Image.LANCZOS).save(path)

def dart():
    n = lambda v: ('%.1f' % v).rstrip('0').rstrip('.')
    flat = lambda p: ', '.join(f'{n(x)}, {n(y)}' for x, y in p)
    L = ['// tool/anatomy/build.py üretir; elle düzenlenmez.', '', '/// Beden çizgisi ve kaslar (yarım beden, sağa sola aynalanır). x orta çizgiden,', '/// y yukarıdan; tuval 340 × 750.',
         'class AnatomyShape {', '  final String muscle;', '  final List<double> points;', '  const AnatomyShape(this.muscle, this.points);', '}', '']
    for nm, img, mus in (('Front', 'full_body', FRONT), ('Back', 'upper_back', BACK)):
        L += [f'const anatomy{nm}Outline = <double>[{flat(outline(img))}];', '', f'const anatomy{nm} = <AnatomyShape>[']
        L += [f"  AnatomyShape('{m}', [{flat(p)}])," for m, p in mus] + ['];', '']
    open('lib/evenly/progress/anatomy_shapes.dart', 'w', encoding='utf-8', newline='\n').write('\n'.join(L))

if __name__ == '__main__':
    preview(sys.argv[1]) if len(sys.argv) > 1 else dart()
