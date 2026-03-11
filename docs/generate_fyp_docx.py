from __future__ import annotations

import re
import zipfile
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from xml.sax.saxutils import escape


DOC_TITLE = "Indoor Plant Disease Detection System Using Deep Learning and Edge AI"
BASE_DIR = Path(__file__).resolve().parent
SOURCE_MD = BASE_DIR / "Indoor_Plant_Disease_Detection_FYP_Documentation.md"
OUTPUT_DOCX = BASE_DIR / "Indoor_Plant_Disease_Detection_FYP_Documentation.docx"


@dataclass
class Block:
    kind: str
    text: str = ""
    level: int = 0


def parse_markdown(text: str) -> list[Block]:
    blocks: list[Block] = []
    paragraph: list[str] = []
    in_code = False

    def flush_paragraph() -> None:
        nonlocal paragraph
        if paragraph:
            joined = " ".join(part.strip() for part in paragraph).strip()
            if joined:
                blocks.append(Block("paragraph", joined))
            paragraph = []

    for raw_line in text.splitlines():
        line = raw_line.rstrip("\n")
        stripped = line.strip()

        if stripped == "```":
            flush_paragraph()
            in_code = not in_code
            continue

        if in_code:
            blocks.append(Block("code", line))
            continue

        if stripped == "<PAGEBREAK>":
            flush_paragraph()
            blocks.append(Block("pagebreak"))
            continue

        if not stripped:
            flush_paragraph()
            continue

        if stripped.startswith("# "):
            flush_paragraph()
            blocks.append(Block("heading", stripped[2:].strip(), 1))
            continue
        if stripped.startswith("## "):
            flush_paragraph()
            blocks.append(Block("heading", stripped[3:].strip(), 2))
            continue
        if stripped.startswith("### "):
            flush_paragraph()
            blocks.append(Block("heading", stripped[4:].strip(), 3))
            continue

        if re.match(r"^\d+\.\s+", stripped):
            flush_paragraph()
            blocks.append(Block("numbered", stripped))
            continue

        if stripped.startswith("- "):
            flush_paragraph()
            blocks.append(Block("bullet", stripped[2:].strip()))
            continue

        paragraph.append(line)

    flush_paragraph()
    return blocks


def parse_runs(text: str) -> list[tuple[str, str]]:
    runs: list[tuple[str, str]] = []
    i = 0
    while i < len(text):
        if text.startswith("**", i):
            end = text.find("**", i + 2)
            if end != -1:
                runs.append(("bold", text[i + 2:end]))
                i = end + 2
                continue
        if text.startswith("`", i):
            end = text.find("`", i + 1)
            if end != -1:
                runs.append(("code", text[i + 1:end]))
                i = end + 1
                continue
        next_positions = [pos for pos in (text.find("**", i), text.find("`", i)) if pos != -1]
        next_pos = min(next_positions) if next_positions else len(text)
        if next_pos == i:
            runs.append(("text", text[i]))
            i += 1
            continue
        runs.append(("text", text[i:next_pos]))
        i = next_pos
    return [run for run in runs if run[1]]


def xml_run(text: str, *, bold: bool = False, code: bool = False) -> str:
    props = []
    if bold:
        props.append("<w:b/>")
    if code:
        props.append('<w:rFonts w:ascii="Consolas" w:hAnsi="Consolas" w:cs="Consolas"/>')
        props.append('<w:sz w:val="20"/>')
    rpr = f"<w:rPr>{''.join(props)}</w:rPr>" if props else ""
    return f'<w:r>{rpr}<w:t xml:space="preserve">{escape(text)}</w:t></w:r>'


def inline_runs_xml(text: str) -> str:
    parts = []
    for kind, value in parse_runs(text):
        if kind == "bold":
            parts.append(xml_run(value, bold=True))
        elif kind == "code":
            parts.append(xml_run(value, code=True))
        else:
            parts.append(xml_run(value))
    if not parts:
        parts.append(xml_run(""))
    return "".join(parts)


def paragraph_xml(style: str | None, text: str, *, prefix: str = "") -> str:
    style_xml = f'<w:pPr><w:pStyle w:val="{style}"/></w:pPr>' if style else "<w:pPr/>"
    return f"<w:p>{style_xml}{inline_runs_xml(prefix + text)}</w:p>"


def code_paragraph_xml(text: str) -> str:
    ppr = (
        "<w:pPr>"
        '<w:pStyle w:val="Code"/>'
        '<w:spacing w:before="0" w:after="0"/>'
        "</w:pPr>"
    )
    return f"<w:p>{ppr}{xml_run(text, code=True)}</w:p>"


def pagebreak_xml() -> str:
    return '<w:p><w:r><w:br w:type="page"/></w:r></w:p>'


def build_document_xml(blocks: list[Block]) -> str:
    body_parts: list[str] = []
    first_heading = True

    for block in blocks:
        if block.kind == "pagebreak":
            body_parts.append(pagebreak_xml())
        elif block.kind == "heading":
            if first_heading and block.level == 1:
                body_parts.append(paragraph_xml("Title", block.text))
                first_heading = False
            elif block.level == 1:
                body_parts.append(paragraph_xml("Heading1", block.text))
            elif block.level == 2:
                body_parts.append(paragraph_xml("Heading2", block.text))
            else:
                body_parts.append(paragraph_xml("Heading3", block.text))
        elif block.kind == "bullet":
            body_parts.append(paragraph_xml(None, block.text, prefix="• "))
        elif block.kind == "numbered":
            body_parts.append(paragraph_xml(None, block.text))
        elif block.kind == "code":
            body_parts.append(code_paragraph_xml(block.text))
        else:
            body_parts.append(paragraph_xml(None, block.text))

    sect_pr = (
        "<w:sectPr>"
        '<w:pgSz w:w="12240" w:h="15840"/>'
        '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" '
        'w:header="708" w:footer="708" w:gutter="0"/>'
        "</w:sectPr>"
    )

    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:wpc="http://schemas.microsoft.com/office/word/2010/wordprocessingCanvas" '
        'xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" '
        'xmlns:o="urn:schemas-microsoft-com:office:office" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
        'xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math" '
        'xmlns:v="urn:schemas-microsoft-com:vml" '
        'xmlns:wp14="http://schemas.microsoft.com/office/word/2010/wordprocessingDrawing" '
        'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" '
        'xmlns:w10="urn:schemas-microsoft-com:office:word" '
        'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:w14="http://schemas.microsoft.com/office/word/2010/wordml" '
        'xmlns:wpg="http://schemas.microsoft.com/office/word/2010/wordprocessingGroup" '
        'xmlns:wpi="http://schemas.microsoft.com/office/word/2010/wordprocessingInk" '
        'xmlns:wne="http://schemas.microsoft.com/office/2006/wordml" '
        'xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape" '
        'mc:Ignorable="w14 wp14">'
        f"<w:body>{''.join(body_parts)}{sect_pr}</w:body>"
        "</w:document>"
    )


def build_styles_xml() -> str:
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        "<w:docDefaults>"
        "<w:rPrDefault><w:rPr>"
        '<w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/>'
        '<w:sz w:val="22"/>'
        '<w:szCs w:val="22"/>'
        "</w:rPr></w:rPrDefault>"
        '<w:pPrDefault><w:pPr><w:spacing w:after="120"/></w:pPr></w:pPrDefault>'
        "</w:docDefaults>"
        '<w:style w:type="paragraph" w:default="1" w:styleId="Normal">'
        '<w:name w:val="Normal"/>'
        "<w:qFormat/>"
        "</w:style>"
        '<w:style w:type="paragraph" w:styleId="Title">'
        '<w:name w:val="Title"/>'
        '<w:basedOn w:val="Normal"/>'
        "<w:qFormat/>"
        '<w:pPr><w:spacing w:before="240" w:after="240"/></w:pPr>'
        '<w:rPr><w:b/><w:sz w:val="32"/></w:rPr>'
        "</w:style>"
        '<w:style w:type="paragraph" w:styleId="Heading1">'
        '<w:name w:val="heading 1"/>'
        '<w:basedOn w:val="Normal"/>'
        "<w:qFormat/>"
        '<w:pPr><w:spacing w:before="240" w:after="120"/></w:pPr>'
        '<w:rPr><w:b/><w:sz w:val="28"/></w:rPr>'
        "</w:style>"
        '<w:style w:type="paragraph" w:styleId="Heading2">'
        '<w:name w:val="heading 2"/>'
        '<w:basedOn w:val="Normal"/>'
        "<w:qFormat/>"
        '<w:pPr><w:spacing w:before="200" w:after="80"/></w:pPr>'
        '<w:rPr><w:b/><w:sz w:val="24"/></w:rPr>'
        "</w:style>"
        '<w:style w:type="paragraph" w:styleId="Heading3">'
        '<w:name w:val="heading 3"/>'
        '<w:basedOn w:val="Normal"/>'
        "<w:qFormat/>"
        '<w:pPr><w:spacing w:before="160" w:after="60"/></w:pPr>'
        '<w:rPr><w:b/><w:sz w:val="22"/></w:rPr>'
        "</w:style>"
        '<w:style w:type="paragraph" w:styleId="Code">'
        '<w:name w:val="Code"/>'
        '<w:basedOn w:val="Normal"/>'
        '<w:pPr><w:spacing w:before="0" w:after="0"/></w:pPr>'
        "<w:rPr>"
        '<w:rFonts w:ascii="Consolas" w:hAnsi="Consolas" w:cs="Consolas"/>'
        '<w:sz w:val="20"/>'
        "</w:rPr>"
        "</w:style>"
        "</w:styles>"
    )


def build_content_types_xml() -> str:
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '<Override PartName="/word/styles.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
        '<Override PartName="/docProps/core.xml" '
        'ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>'
        '<Override PartName="/docProps/app.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>'
        "</Types>"
    )


def build_root_rels_xml() -> str:
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
        'Target="word/document.xml"/>'
        '<Relationship Id="rId2" '
        'Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" '
        'Target="docProps/core.xml"/>'
        '<Relationship Id="rId3" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" '
        'Target="docProps/app.xml"/>'
        "</Relationships>"
    )


def build_document_rels_xml() -> str:
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"/>'
    )


def build_core_xml() -> str:
    timestamp = datetime.now(timezone.utc).replace(microsecond=0).isoformat()
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" '
        'xmlns:dc="http://purl.org/dc/elements/1.1/" '
        'xmlns:dcterms="http://purl.org/dc/terms/" '
        'xmlns:dcmitype="http://purl.org/dc/dcmitype/" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">'
        f"<dc:title>{escape(DOC_TITLE)}</dc:title>"
        "<dc:creator>Codex</dc:creator>"
        "<cp:lastModifiedBy>Codex</cp:lastModifiedBy>"
        f'<dcterms:created xsi:type="dcterms:W3CDTF">{timestamp}</dcterms:created>'
        f'<dcterms:modified xsi:type="dcterms:W3CDTF">{timestamp}</dcterms:modified>'
        "</cp:coreProperties>"
    )


def build_app_xml() -> str:
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" '
        'xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">'
        "<Application>Microsoft Office Word</Application>"
        "</Properties>"
    )


def write_docx(output_path: Path, document_xml: str) -> None:
    with zipfile.ZipFile(output_path, "w", compression=zipfile.ZIP_DEFLATED) as docx:
        docx.writestr("[Content_Types].xml", build_content_types_xml())
        docx.writestr("_rels/.rels", build_root_rels_xml())
        docx.writestr("docProps/core.xml", build_core_xml())
        docx.writestr("docProps/app.xml", build_app_xml())
        docx.writestr("word/document.xml", document_xml)
        docx.writestr("word/styles.xml", build_styles_xml())
        docx.writestr("word/_rels/document.xml.rels", build_document_rels_xml())


def main() -> None:
    markdown = SOURCE_MD.read_text(encoding="utf-8")
    blocks = parse_markdown(markdown)
    document_xml = build_document_xml(blocks)
    write_docx(OUTPUT_DOCX, document_xml)
    print(f"Generated: {OUTPUT_DOCX}")


if __name__ == "__main__":
    main()
