# -*- coding: utf-8 -*-
#
# Copyright (C) 2010 Hidekazu Ohnishi
# Copyright (C) 2014-2021 Frode Solheim
#
# This software is released under the terms of the BSD license.
# For more information see the COPYING.txt file in this directory.

from setuptools import setup, Extension
import os.path
import sys
import platform

extra_compile_args = []
extra_link_args = []
if sys.platform == "darwin" and platform.machine() == "i386":
    extra_compile_args.append("-m32")
    extra_link_args.append("-m32")

lzhlib = Extension(
    "lzhlib",
    extra_compile_args=extra_compile_args,
    extra_link_args=extra_link_args,
    define_macros=[("MAJOR_VERSION", "0"), ("MINOR_VERSION", "2")],
    sources=["lzhlib.c"],
)

with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "README.md"),
          encoding="UTF-8") as f:
    long_description = f.read()

setup(
    name="lhafile",
    packages=["lhafile"],
    version="0.4.1",
    description="LHA archive support for Python",
    long_description=long_description,
    long_description_content_type="text/markdown",
    author="Hidekazu Ohnishi",
    author_email="the-o@neotitans.net",
    maintainer="Frode Solheim",
    maintainer_email="frode@solheim.dev",
    url="https://github.com/FrodeSolheim/python-lhafile/",
    download_url="https://pypi.org/project/lhafile/",
    license="BSD",
    keywords=[],
    classifiers=[
        "Development Status :: 4 - Beta",
        "Intended Audience :: Developers",
        "License :: OSI Approved :: BSD License",
        "Programming Language :: Python :: 3",
        "Programming Language :: Python :: 3 :: Only",
        "Topic :: System :: Archiving",
    ],
    ext_modules=[lzhlib],
    python_requires=">=3.9",
)
