#!/usr/bin/env python3
"""Copy the product units into a build directory and alias Delphi RTL unit names.

The procedure bodies are copied unchanged. Unit-name aliases exist so Free
Pascal can compile the same units the Delphi converter compiles.
"""

import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = pathlib.Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)

UNITS = [
    "Pkg.Json.Mapper.pas",
    "Pkg.Json.StubField.pas",
    "Pkg.Json.JSONName.pas",
    "Pkg.Json.Lists.pas",
    "Pkg.Json.JsonValueHelper.pas",
    "Pkg.Json.ReservedWords.pas",
    "Pkg.Json.Settings.pas",
    "Pkg.Json.DTO.pas",
    "Pkg.JSON.SubTypes.pas",
]

REPLACEMENTS = [
    ("System.Generics.Collections", "Generics.Collections"),
    ("System.Generics.Defaults", "Generics.Defaults"),
    ("System.SysUtils", "SysUtils"),
    ("System.Sysutils", "SysUtils"),
    ("System.StrUtils", "StrUtils"),
    ("System.Strutils", "StrUtils"),
    ("System.DateUtils", "DateUtils"),
    ("System.Classes", "Classes"),
]


def rewrite(text: str) -> str:
    out = []
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if ch == "'":
            j = i + 1
            while j < n:
                if text[j] == "'":
                    if j + 1 < n and text[j + 1] == "'":
                        j += 2
                        continue
                    j += 1
                    break
                j += 1
            out.append(text[i:j])
            i = j
            continue
        replaced = False
        for old, new in REPLACEMENTS:
            if text.startswith(old, i):
                out.append(new)
                i += len(old)
                replaced = True
                break
        if not replaced:
            out.append(ch)
            i += 1
    return "".join(out)


def extract_procedure(source: str, signature: str) -> str:
    start = source.find(signature)
    if start < 0:
        raise SystemExit(f"missing procedure: {signature}")
    end = source.find("\nend;", start)
    if end < 0:
        raise SystemExit(f"missing end for: {signature}")
    return source[start : end + len("\nend;")]


def main() -> None:
    for name in UNITS:
        src = (ROOT / name).read_text(encoding="utf-8")
        text = rewrite(src)
        if name == "Pkg.Json.DTO.pas":
            # Free Pascal 3.3.1 rejects these generic constraints. Neither method
            # is used while parsing JSON or scanning field names.
            text = text.replace(
                "    function ObjectList<T: class>(var aList: TObjectList<T>; aSource: TArray<T>): TObjectList<T>;\n",
                "",
            )
            text = text.replace(
                "    function Clone<T: TJsonDTO, constructor>: T;\n",
                "",
            )
            text = text.replace(
                "function TJsonDTO.Clone<T>: T;\n"
                "begin\n"
                "  Result := T.Create;\n"
                "  Result.AsJson := AsJson;\n"
                "end;\n\n",
                "",
            )
            start = text.find("function TArrayMapper.ObjectList<T>(")
            if start < 0:
                raise SystemExit("ObjectList implementation not found")
            end = text.find("procedure TArrayMapper.RefreshArray<T>", start)
            if end < 0:
                raise SystemExit("RefreshArray not found")
            text = text[:start] + text[end:]
        (OUT / name).write_text(text, encoding="utf-8")

    web = (ROOT / "unigui" / "web" / "Main.pas").read_text(encoding="utf-8")
    mobile = (ROOT / "unigui" / "mobile" / "Mainm.pas").read_text(encoding="utf-8")
    web_proc = extract_procedure(web, "procedure TMainForm.btnGenerateClick(Sender: TObject);")
    web_proc = web_proc.replace(
        "procedure TMainForm.btnGenerateClick(Sender: TObject);",
        "procedure TWebHarness.btnGenerateClick(Sender: TObject);",
        1,
    )
    mobile_proc = extract_procedure(mobile, "procedure TMainmForm.btnGenerateClick(Sender: TObject);")
    mobile_proc = mobile_proc.replace(
        "procedure TMainmForm.btnGenerateClick(Sender: TObject);",
        "procedure TMobileHarness.btnGenerateClick(Sender: TObject);",
        1,
    )
    (OUT / "web_click.inc").write_text(web_proc + "\n", encoding="utf-8")
    (OUT / "mobile_click.inc").write_text(mobile_proc + "\n", encoding="utf-8")

    # The product spells these unit names with different case in different uses
    # clauses. Linux file lookup is case-sensitive.
    for alias, target in (
        ("Pkg.Json.SubTypes.pas", "Pkg.JSON.SubTypes.pas"),
        ("Pkg.JSON.StubField.pas", "Pkg.Json.StubField.pas"),
    ):
        link = OUT / alias
        if not link.exists():
            link.symlink_to(target)


if __name__ == "__main__":
    main()
