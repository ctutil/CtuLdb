#!/bin/bash
asciidoctor -r asciidoctor-diagram README.adoc
links -dump README.html > README.TXT
