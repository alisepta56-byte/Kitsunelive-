import cv2, numpy as np
from PIL import Image
cap = cv2.VideoCapture('gift_mobil.mp4')
cap.set(cv2.CAP_PROP_POS_FRAMES, 48)
ok, f = cap.read()
rgb = cv2.cvtColor(f, cv2.COLOR_BGR2RGB)
lum = rgb.max(axis=2).astype(float)
alpha = np.clip((lum - 55) / 70, 0, 1)
alpha = np.power(alpha, 0.8) * 255
alpha[int(alpha.shape[0] * 0.58):, :] = 255
out = np.dstack([rgb, alpha.astype(np.uint8)])
tengah = Image.fromarray(out, 'RGBA').resize((720, 533))
latar = Image.new('RGBA', (720, 900), (240, 200, 170, 255))
latar.alpha_composite(tengah, (0, 900 - 533))
latar.convert('RGB').save('contoh_gift.png')
print('uji langit transparan jadi')
