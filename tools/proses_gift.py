import cv2, numpy as np
from PIL import Image
cap = cv2.VideoCapture('gift_mobil.mp4')
frames = []
i = 0
prev = None
while True:
    ok, f = cap.read()
    if not ok:
        break
    if i % 2 == 0:
        h, w = f.shape[:2]
        mask = np.zeros((h + 2, w + 2), np.uint8)
        for x, y in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]:
            cv2.floodFill(f, mask, (x, y), (0, 0, 0),
                          (28, 28, 28), (28, 28, 28), 4)
        alpha = np.where(mask[1:-1, 1:-1] > 0, 0, 255).astype(np.uint8)
        alpha = cv2.morphologyEx(alpha, cv2.MORPH_CLOSE,
                                 np.ones((7, 7), np.uint8))
        alpha = cv2.GaussianBlur(alpha, (5, 5), 0)
        if prev is not None:
            alpha = cv2.addWeighted(alpha, 0.65, prev, 0.35, 0)
        prev = alpha
        rgb = cv2.cvtColor(f, cv2.COLOR_BGR2RGB)
        a = np.dstack([rgb, alpha])
        frames.append(Image.fromarray(a, 'RGBA').resize((560, 414)))
    i += 1
tujuan = 'assets/gift_animations/mobil_kitsune_transparan.webp'
frames[0].save(tujuan, save_all=True, append_images=frames[1:],
               duration=83, loop=0, quality=88, method=4)
print('frame', len(frames))
