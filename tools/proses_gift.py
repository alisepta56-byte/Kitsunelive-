import cv2, numpy as np
from PIL import Image
from rembg import remove, new_session
sesi = new_session('birefnet-general-lite')
cap = cv2.VideoCapture('gift_mobil.mp4')
cap.set(cv2.CAP_PROP_POS_FRAMES, 48)
ok, f = cap.read()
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
tengah = Image.fromarray(a, 'RGBA').resize((720, 533))
latar = Image.new('RGBA', tengah.size, (30, 20, 50, 255))
latar.alpha_composite(tengah)
latar.convert('RGB').save('contoh_gift.png')
print('uji 1 frame jadi')
