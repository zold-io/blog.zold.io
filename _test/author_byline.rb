# SPDX-FileCopyrightText: Copyright (c) 2018-2026 Zerocracy
# SPDX-License-Identifier: MIT

require 'fileutils'
require 'jekyll'
require 'tmpdir'

Dir.mktmpdir('byline', Dir.pwd) do |directory|
  source = File.join(directory, 'source')
  destination = File.join(directory, 'site')
  FileUtils.mkdir_p(File.join(source, '_posts'))
  FileUtils.cp_r(%w[_layouts index.html], source)
  File.write(File.join(source, '_posts/2019-08-27-example.md'), <<~POST)
    ---
    layout: post
    title: Example
    author:
      name: Alice & Frances
    ---
    An example article.
  POST
  Jekyll::Site.new(Jekyll.configuration(
    'source' => source,
    'destination' => destination,
    'config' => File.expand_path('_config.yml'),
    'disable_disk_cache' => true,
    'quiet' => true
  )).process
  pages = %w[2019/08/27/example.html index.html]
  missing = pages.reject do |page|
    File.read(File.join(destination, page)).match?(
      /<ul class="subline">\s*<li>\s*Alice &amp; Frances\s*<\/li>/
    )
  end
  abort "The plain-text byline is missing from #{missing.join(', ')}" unless missing.empty?
end
