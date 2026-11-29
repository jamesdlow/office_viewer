"""Writes a PowerPoint test deck for slide backgrounds, built from the
office_viewer sample deck (argv[1]) and written to argv[2].

  master   pale accent1 (lumMod/lumOff) background + a blue bar shape
  slide 2  its own solid cream background
  slide 3  vertical gradient background
  slide 4  picture background (the deck's image1.png)
  slide 5  theme background style (bgRef idx=1001) in accent6
  slide 6  showMasterSp="0": master shapes hidden
  slides 1, 7, 8 inherit the master
"""
import re
import sys
import zipfile

src, dst = sys.argv[1], sys.argv[2]
zin = zipfile.ZipFile(src)
files = {n: zin.read(n) for n in zin.namelist()}

sz = re.search(rb'<p:sldSz cx="(\d+)" cy="(\d+)"', files['ppt/presentation.xml'])
cx, cy = int(sz.group(1)), int(sz.group(2))


def set_bg(name, bg_xml):
    x = files[name].decode('utf-8')
    x = re.sub(r'<p:bg>.*?</p:bg>', '', x, flags=re.S)
    x = re.sub(r'(<p:cSld[^>]*>)', r'\1' + bg_xml, x, count=1)
    files[name] = x.encode('utf-8')


set_bg('ppt/slideMasters/slideMaster1.xml',
       '<p:bg><p:bgPr><a:solidFill><a:schemeClr val="accent1"><a:lumMod val="20000"/>'
       '<a:lumOff val="80000"/></a:schemeClr></a:solidFill><a:effectLst/></p:bgPr></p:bg>')
bar_h = cy // 18
bar = ('<p:sp><p:nvSpPr><p:cNvPr id="999" name="Footer Bar"/><p:cNvSpPr/><p:nvPr/></p:nvSpPr>'
       f'<p:spPr><a:xfrm><a:off x="0" y="{cy - bar_h}"/><a:ext cx="{cx}" cy="{bar_h}"/></a:xfrm>'
       '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom><a:solidFill><a:schemeClr val="accent1"/></a:solidFill>'
       '<a:ln><a:noFill/></a:ln></p:spPr></p:sp>')
m = files['ppt/slideMasters/slideMaster1.xml'].decode('utf-8')
m = m.replace('</p:spTree>', bar + '</p:spTree>', 1)
files['ppt/slideMasters/slideMaster1.xml'] = m.encode('utf-8')

set_bg('ppt/slides/slide2.xml',
       '<p:bg><p:bgPr><a:solidFill><a:srgbClr val="FFF4E0"/></a:solidFill><a:effectLst/></p:bgPr></p:bg>')
set_bg('ppt/slides/slide3.xml',
       '<p:bg><p:bgPr><a:gradFill rotWithShape="1"><a:gsLst>'
       '<a:gs pos="0"><a:schemeClr val="accent1"><a:tint val="40000"/></a:schemeClr></a:gs>'
       '<a:gs pos="100000"><a:schemeClr val="bg1"/></a:gs></a:gsLst>'
       '<a:lin ang="5400000" scaled="0"/></a:gradFill><a:effectLst/></p:bgPr></p:bg>')
set_bg('ppt/slides/slide4.xml',
       '<p:bg><p:bgPr><a:blipFill dpi="0" rotWithShape="1"><a:blip r:embed="rIdBg"/><a:srcRect/>'
       '<a:stretch><a:fillRect/></a:stretch></a:blipFill><a:effectLst/></p:bgPr></p:bg>')
rels = files['ppt/slides/_rels/slide4.xml.rels'].decode('utf-8')
rels = rels.replace('</Relationships>',
                    '<Relationship Id="rIdBg" Type="http://schemas.openxmlformats.org/officeDocument/2006/'
                    'relationships/image" Target="../media/image1.png"/></Relationships>')
files['ppt/slides/_rels/slide4.xml.rels'] = rels.encode('utf-8')
set_bg('ppt/slides/slide5.xml', '<p:bg><p:bgRef idx="1001"><a:schemeClr val="accent6"/></p:bgRef></p:bg>')
s6 = files['ppt/slides/slide6.xml'].decode('utf-8')
s6 = re.sub(r'<p:sld ', '<p:sld showMasterSp="0" ', s6, count=1)
files['ppt/slides/slide6.xml'] = s6.encode('utf-8')

with zipfile.ZipFile(dst, 'w', zipfile.ZIP_DEFLATED) as z:
    for name in zin.namelist():
        z.writestr(name, files[name])
print('wrote', dst)
