import cv2, numpy as np
from PIL import Image
from rembg import remove, new_session
sesi = new_session('isnet-general-use')
cap = cv2.VideoCapture('gift_mobil.mp4')
frames = []
i = 0
while True:
    ok, f = cap.read()
    if not ok:
        break
    if i % 2 == 0:
        rgb = cv2.cvtColor(f, cv2.COLOR_BGR2RGB)
        out = remove(Image.fromarray(rgb), session=sesi)
        a = np.array(out)
        trans = (a[:, :, 3] < 128).astype(np.uint8)
        n, lab = cv2.connectedComponents(trans, 4)
        tepi = np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])
        border = set(np.unique(tepi)) - {0}
        hole = np.isin(lab, list(set(range(1, n)) - border))
        a[hole, 3] = 255
        a[hole, :3] = rgb[hole]
        frames.append(Image.fromarray(a, 'RGBA').resize((560, 414)))
    i += 1
tujuan = 'assets/gift_animations/mobil_kitsune_transparan.webp'
frames[0].save(tujuan, save_all=True, append_images=frames[1:],
               duration=83, loop=0, quality=88, method=4)
print('frame', len(frames))
