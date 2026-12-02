import sys, numpy as np, cv2
from PIL import Image
from scipy import ndimage as ndi
def key(img, tol=26, magenta=False, holes=False, halo=0):
    a = np.asarray(img.convert('RGB')).astype(np.int16)
    h,w,_ = a.shape
    corners = np.concatenate([a[:8,:8].reshape(-1,3),a[:8,-8:].reshape(-1,3),a[-8:,:8].reshape(-1,3),a[-8:,-8:].reshape(-1,3)])
    bg = np.median(corners,0)
    d = np.sqrt(((a-bg)**2).sum(-1))
    cand = d < tol
    lab,_ = ndi.label(cand)
    border = set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]]))) - {0}
    bgmask = np.isin(lab, list(border))
    if holes:
        # tło zamknięte w środku (pętla sznurka, szpara suwmiarki): płaskie, w kolorze tła
        tight = d < 12
        # otwarcie usuwa cienkie smugi połysku na stali, zostają prawdziwe otwory
        lab3, n3 = ndi.label(ndi.binary_opening(tight & ~bgmask, iterations=int(holes)) if int(holes) > 0 else tight & ~bgmask)
        if n3:
            sizes3 = ndi.sum(lab3 > 0, lab3, range(1, n3 + 1))
            bgmask |= np.isin(lab3, [i + 1 for i, s in enumerate(sizes3) if s >= 120])
    if halo:
        # poświata: płynne przejście od tła; zalewanie porównuje z sąsiadem, więc zjada
        # gładki gradient i staje na wyraźnym konturze
        img8 = np.ascontiguousarray(a.astype(np.uint8))
        ff = np.zeros((h + 2, w + 2), np.uint8)
        for y, x in [(0, 0), (0, w - 1), (h - 1, 0), (h - 1, w - 1), (0, w // 2), (h - 1, w // 2), (h // 2, 0), (h // 2, w - 1)]:
            if ff[y + 1, x + 1] == 0:
                cv2.floodFill(img8, ff, (x, y), 0, (halo,) * 3, (halo,) * 3, 4 | cv2.FLOODFILL_MASK_ONLY | (255 << 8))
        bgmask |= ff[1:-1, 1:-1] > 0
    if magenta:
        m = (a[...,0]>170)&(a[...,2]>170)&(a[...,1]<120)
        lab2,n = ndi.label(m); 
        if n:
            sizes = ndi.sum(m,lab2,range(1,n+1)); big = np.argmax(sizes)+1
            mm = lab2==big
            mm = ndi.binary_fill_holes(mm)
            bgmask |= ndi.binary_dilation(mm, iterations=2)
    # soft edge: alpha ramps over 2px outside the solid area
    fg = ~bgmask
    fg = ndi.binary_opening(fg, iterations=1)
    dist = cv2.distanceTransform(fg.astype(np.uint8), cv2.DIST_L2, 3)
    alpha = np.clip(dist/1.6, 0, 1)
    # szara obwódka: piksele w kolorze tła tuż przy krawędzi (do 3 px) też są tłem
    near = ndi.binary_dilation(~fg, iterations=3) & fg & (d < 16)
    alpha[near] = 0
    out = np.dstack([a.astype(np.uint8), (alpha*255).astype(np.uint8)])
    return Image.fromarray(out, 'RGBA')
def bbox_crop(im, pad=4):
    bb = im.getbbox(); x0,y0,x1,y1 = bb
    return im.crop((max(0,x0-pad),max(0,y0-pad),min(im.width,x1+pad),min(im.height,y1+pad)))


def drop_strays(im):
    # Kawałki sąsiednich ikon wpadają do komórki od brzegu: usuwamy plamy, które
    # dotykają brzegu komórki i nie są największą plamą.
    a = np.asarray(im).copy()
    m = a[..., 3] > 20
    lab, n = ndi.label(ndi.binary_dilation(m, iterations=3))
    if n < 2:
        return im
    sizes = ndi.sum(m, lab, range(1, n + 1))
    main = np.argmax(sizes) + 1
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0, main}
    for i in edge:
        a[lab == i, 3] = 0
    return Image.fromarray(a, 'RGBA')


def demagenta(im):
    # magenta nie występuje w rysunkach: każdy piksel "magentowy" (R i B wyraźnie ponad G) traci
    # krycie proporcjonalnie, także w szparach za małych na wycinanie dziur (siatka wózka, linki
    # spadochronu); resztę różowego nalotu przy krawędziach zbijamy w kolorze
    a = np.asarray(im).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    m = np.clip(np.minimum(r, b) - g, 0, None)
    a[..., 3] = np.minimum(a[..., 3], np.clip(1 - (m - 50) / 110, 0, 1) * 255)
    ex = np.clip(m - 15, 0, None)
    a[..., 0] -= ex
    a[..., 2] -= ex
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')
