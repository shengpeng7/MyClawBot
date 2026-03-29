# -*- coding: utf-8 -*-
import zipfile
import xml.etree.ElementTree as ET
import os
import sys
import glob

# Set stdout encoding to utf-8
sys.stdout.reconfigure(encoding='utf-8')

# Find the latest docx file in inbound directory
inbound_dir = r'C:\Users\ZhuanZ1\.openclaw\media\inbound'
docx_files = glob.glob(os.path.join(inbound_dir, '*.docx'))

# Sort by modification time, get the latest
docx_files.sort(key=os.path.getmtime, reverse=True)

if not docx_files:
    print("No docx file found")
    sys.exit(1)

docx_file = docx_files[0]
print(f"Reading: {os.path.basename(docx_file)}")
print("=" * 50)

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