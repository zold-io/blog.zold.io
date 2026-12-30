# SPDX-FileCopyrightText: Copyright (c) 2018-2026 Zerocracy
# SPDX-License-Identifier: MIT

require 'uri'

article = File.read('_site/2018/07/30/how-fast-is-zold.html')
equations = article.scan(%r{https://latex\.codecogs\.com/svg\.latex\?([^'"\s<>]+)}).flatten
equations.map! { |equation| URI::DEFAULT_PARSER.unescape(equation) }
abort 'The processing-time equation disagrees with the 10 microseconds per transaction in the example' unless
  equations.include?('P=50ms+50000\times 10\mu s+350ms=900ms')
