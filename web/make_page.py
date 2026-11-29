#!/usr/bin/env python3
"""Builds index.html, one standalone page, from page.html and knights.js.

    python3 make_page.py            -> index.html (with doctype and head)
    python3 make_page.py --fragment OUT  -> the page without them, for hosts
                                        that supply their own skeleton
"""
import os, sys

here = os.path.dirname(os.path.abspath(__file__))
page = open(os.path.join(here, "page.html")).read()
js = open(os.path.join(here, "knights.js")).read()
body = page.replace("@@KNIGHTS@@", js)

if len(sys.argv) == 3 and sys.argv[1] == "--fragment":
    open(sys.argv[2], "w").write(body)
else:
    doc = ('<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n'
           '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n'
           '<style>body{margin:0}[hidden]{display:none!important}</style>\n'
           + body.replace("</style>\n", "</style>\n</head>\n<body>\n", 1) + "\n</body>\n</html>\n")
    open(os.path.join(here, "index.html"), "w").write(doc)
    print("index.html", len(doc), "bytes")
