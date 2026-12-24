import cv2, numpy as np
from PIL import Image
cap = cv2.VideoCapture('gift_mobil.mp4')
frames = []
while True:
    ok, f = cap.read()
    if not ok:
        break
    rgb = cv2.cvtColor(f, cv2.COLOR_BGR2RGB)
    lum = rgb.max(axis=2).astype(float)
    alpha = np.clip((lum - 55) / 70, 0, 1)
    alpha = np.power(alpha, 0.8) * 255
    alpha[int(alpha.shape[0] * 0.58):, :] = 255
    out = np.dstack([rgb, alpha.astype(np.uint8)])
    frames.append(Image.fromarray(out, 'RGBA').resize((720, 533)))
tujuan = 'assets/gift_animations/mobil_kitsune_transparan.webp'
frames[0].save(tujuan, save_all=True, append_images=frames[1:],
               duration=42, loop=1, quality=92, method=4)
print('frame', len(frames))
tengah = frames[len(frames) // 2]
latar = Image.new('RGBA', (720, 900), (240, 200, 170, 255))
latar.alpha_composite(tengah, (0, 900 - 533))
latar.convert('RGB').save('contoh_gift.png')
print('contoh jadi')
