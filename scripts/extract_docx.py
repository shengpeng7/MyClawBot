# -*- coding: utf-8 -*-
import zipfile
import xml.etree.ElementTree as ET
import os
import sys

# Set stdout encoding to utf-8
sys.stdout.reconfigure(encoding='utf-8')

# Find the docx file
inbound_dir = r'C:\Users\ZhuanZ1\.openclaw\media\inbound'
docx_file = None
for f in os.listdir(inbound_dir):
    if f.endswith('.docx'):
        docx_file = os.path.join(inbound_dir, f)
        break

if not docx_file:
    print("No docx file found")
    sys.exit(1)

# Extract text from docx
with zipfile.ZipFile(docx_file, 'r') as z:
    xml_content = z.read('word/document.xml')

root = ET.fromstring(xml_content)

# Find all text elements
texts = []
for elem in root.iter():
    if elem.tag == '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}t':
        if elem.text:
            texts.append(elem.text)
    elif elem.tag == '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}p':
        texts.append('\n')

print(''.join(texts))