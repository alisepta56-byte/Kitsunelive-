import cv2, numpy as np
from PIL import Image
cap = cv2.VideoCapture('gift_mobil.mp4')
frames = []
i = 0
while True:
    ok, f = cap.read()
    if not ok:
        break
    i += 1
    if i % 2:
        continue
    rgb = cv2.cvtColor(f, cv2.COLOR_BGR2RGB)
    lum = rgb.max(axis=2).astype(float)
    alpha = np.clip((lum - 55) / 70, 0, 1)
    alpha = np.power(alpha, 0.8) * 255
    alpha[int(alpha.shape[0] * 0.58):, :] = 255
    out = np.dstack([rgb, alpha.astype(np.uint8)])
    frames.append(Image.fromarray(out, 'RGBA').resize((480, 355)))
tujuan = 'assets/gift_animations/mobil_kitsune_transparan.webp'
frames[0].save(tujuan, save_all=True, append_images=frames[1:],
               duration=83, loop=0, quality=82, method=6)
print('frame', len(frames))
