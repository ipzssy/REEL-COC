# -*- coding: utf-8 -*-
"""Petit générateur .docx sans dépendance (bibliothèque standard + Pillow pour la taille des images).

Usage : python tools/doc_word.py source.md sortie.docx
Syntaxe reconnue dans la source :
  # Titre 1 / ## Titre 2 / ### Titre 3
  - puce
  | a | b |   (tableau ; la première ligne est l'en-tête ; les lignes |---| sont ignorées)
  ![légende](chemin/image.jpg)
  **gras** dans le texte
  ligne vide = nouveau paragraphe
"""
import re
import sys
import zipfile
from pathlib import Path
from xml.sax.saxutils import escape

from PIL import Image

LARGEUR_CM = 16.0
EMU_CM = 360000


def runs(text):
    out = []
    for k, part in enumerate(re.split(r"\*\*", text)):
        if not part:
            continue
        b = "<w:rPr><w:b/></w:rPr>" if k % 2 else ""
        out.append(f'<w:r>{b}<w:t xml:space="preserve">{escape(part)}</w:t></w:r>')
    return "".join(out)


def para(text, style=None):
    ps = f'<w:pPr><w:pStyle w:val="{style}"/></w:pPr>' if style else ""
    return f"<w:p>{ps}{runs(text)}</w:p>"


def table(rows):
    cells = []
    for r, row in enumerate(rows):
        tc = ""
        for c in row:
            shade = '<w:shd w:val="clear" w:color="auto" w:fill="DCE6F2"/>' if r == 0 else ""
            txt = f"**{c}**" if r == 0 else c
            tc += f"<w:tc><w:tcPr>{shade}</w:tcPr>{para(txt)}</w:tc>"
        cells.append(f"<w:tr>{tc}</w:tr>")
    borders = "".join(f'<w:{b} w:val="single" w:sz="4" w:space="0" w:color="999999"/>' for b in ("top", "left", "bottom", "right", "insideH", "insideV"))
    return f'<w:tbl><w:tblPr><w:tblW w:w="5000" w:type="pct"/><w:tblBorders>{borders}</w:tblBorders></w:tblPr>{"".join(cells)}</w:tbl>' + para("")


def image_xml(rid, n, path, caption):
    w, h = Image.open(path).size
    cx = int(LARGEUR_CM * EMU_CM)
    cy = int(cx * h / w)
    pic = (
        f'<w:p><w:pPr><w:jc w:val="center"/></w:pPr><w:r><w:drawing><wp:inline><wp:extent cx="{cx}" cy="{cy}"/>'
        f'<wp:docPr id="{n}" name="Image{n}"/><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
        f'<pic:pic><pic:nvPicPr><pic:cNvPr id="{n}" name="Image{n}"/><pic:cNvPicPr/></pic:nvPicPr>'
        f'<pic:blipFill><a:blip r:embed="{rid}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
        f'<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="{cx}" cy="{cy}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>'
        f"</pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>"
    )
    return pic + (para(caption, "Legende") if caption else "")


def build(src, dst):
    lines = Path(src).read_text(encoding="utf-8").splitlines()
    body, media, buf, rows = [], [], [], []

    def flush():
        if buf:
            body.append(para(" ".join(buf)))
            buf.clear()
        if rows:
            body.append(table(rows[:]))
            rows.clear()

    base = Path(src).parent
    for ln in lines:
        s = ln.rstrip()
        m = re.match(r"^!\[(.*)\]\((.+)\)$", s)
        if s.startswith("|"):
            if buf:
                body.append(para(" ".join(buf)))
                buf.clear()
            if not re.match(r"^\|[\s\-|:]+\|$", s):
                rows.append([c.strip() for c in s.strip("|").split("|")])
            continue
        if rows:
            flush()
        if not s:
            flush()
        elif s.startswith("#"):
            flush()
            lvl = len(s) - len(s.lstrip("#"))
            body.append(para(s.lstrip("#").strip(), f"Titre{min(lvl, 3)}"))
        elif s.startswith("- "):
            flush()
            body.append(para("•  " + s[2:], "Puce"))
        elif m:
            flush()
            p = (base / m.group(2)).resolve()
            n = len(media) + 1
            media.append(p)
            body.append(image_xml(f"rIdImg{n}", n, p, m.group(1)))
        else:
            buf.append(s)
    flush()

    ns = (
        'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
        'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" '
        'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
        'xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"'
    )
    sect = '<w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="567" w:footer="567" w:gutter="0"/></w:sectPr>'
    doc = f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document {ns}><w:body>{"".join(body)}{sect}</w:body></w:document>'

    def style(sid, name, size, bold=False, color="000000", italic=False, before=0, after=120):
        b = "<w:b/>" if bold else ""
        i = "<w:i/>" if italic else ""
        return (
            f'<w:style w:type="paragraph" w:styleId="{sid}"><w:name w:val="{name}"/><w:basedOn w:val="Normal"/>'
            f'<w:pPr><w:spacing w:before="{before}" w:after="{after}"/>{"<w:keepNext/>" if sid.startswith("Titre") else ""}</w:pPr>'
            f'<w:rPr>{b}{i}<w:color w:val="{color}"/><w:sz w:val="{size}"/></w:rPr></w:style>'
        )

    styles = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/><w:sz w:val="21"/><w:lang w:val="fr-FR"/></w:rPr></w:rPrDefault>'
        '<w:pPrDefault><w:pPr><w:spacing w:after="100" w:line="264" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults>'
        '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>'
        + style("Titre1", "heading 1", 34, True, "1F3864", before=360, after=160)
        + style("Titre2", "heading 2", 27, True, "2E5597", before=280, after=120)
        + style("Titre3", "heading 3", 23, True, "404040", before=200, after=80)
        + style("Puce", "Puce", 21, after=60).replace("<w:pPr>", '<w:pPr><w:ind w:left="360"/>')
        + style("Legende", "caption", 18, italic=True, color="595959", after=240).replace("<w:pPr>", '<w:pPr><w:jc w:val="center"/>')
        + "</w:styles>"
    )
    rels = "".join(
        f'<Relationship Id="rIdImg{k + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/img{k + 1}{p.suffix.lower()}"/>'
        for k, p in enumerate(media)
    )
    doc_rels = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rIdStyles" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
        f"{rels}</Relationships>"
    )
    types = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Default Extension="jpg" ContentType="image/jpeg"/><Default Extension="jpeg" ContentType="image/jpeg"/><Default Extension="png" ContentType="image/png"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/></Types>'
    )
    root_rels = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'
    )
    with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", types)
        z.writestr("_rels/.rels", root_rels)
        z.writestr("word/document.xml", doc)
        z.writestr("word/styles.xml", styles)
        z.writestr("word/_rels/document.xml.rels", doc_rels)
        for k, p in enumerate(media):
            z.write(p, f"word/media/img{k + 1}{p.suffix.lower()}")
    print(f"{dst} : {len(body)} blocs, {len(media)} images")


if __name__ == "__main__":
    build(sys.argv[1], sys.argv[2])
