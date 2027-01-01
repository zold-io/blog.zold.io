# SPDX-FileCopyrightText: Copyright (c) 2018-2026 Zerocracy
# SPDX-License-Identifier: MIT

from html.parser import HTMLParser
from pathlib import Path
from shutil import copytree
from subprocess import run
from tempfile import TemporaryDirectory
from unittest import TestCase, main


class Metadata(HTMLParser):
    """Collect metadata attributes by their HTML names and properties."""

    def __init__(self):
        super().__init__()
        self.values = {}

    def handle_starttag(self, tag, attrs):
        if tag == 'meta':
            attributes = dict(attrs)
            for key in ('name', 'property'):
                if key in attributes:
                    self.values[attributes[key]] = attributes.get('content')


class TestMetadata(TestCase):
    """Check the metadata that readers extract from a rendered post."""

    def test_keeps_quoted_titles_and_descriptions(self):
        title = 'What Does "Consensus" Mean?'
        description = 'A guide to "nodes" & peers'
        with TemporaryDirectory() as directory:
            source = Path(directory)
            copytree('_layouts', source / '_layouts')
            posts = source / '_posts'
            posts.mkdir()
            (posts / '2018-08-03-preview.md').write_text(
                f"---\nlayout: post\npermalink: /preview.html\ntitle: '{title}'\n"
                "description: >\n  A guide to\n  \"nodes\" & peers\n---\n",
                encoding='utf-8',
            )
            target = source / '_site'
            run(
                ['bundle', 'exec', 'jekyll', 'build', '--source', directory,
                 '--destination', str(target), '--disable-disk-cache', '--quiet'],
                check=True, timeout=60,
            )
            metadata = Metadata()
            metadata.feed((target / 'preview.html').read_text(encoding='utf-8'))
        expected = {
            'description': description,
            'twitter:title': title,
            'og:title': title,
            'twitter:description': description,
            'og:description': description,
        }
        self.assertEqual(
            {key: metadata.values.get(key) for key in expected},
            expected,
            'Rendered metadata did not preserve the full title and description',
        )


if __name__ == '__main__':
    main()
