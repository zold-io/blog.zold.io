# SPDX-FileCopyrightText: Copyright (c) 2018-2026 Zerocracy
# SPDX-License-Identifier: MIT

css = File.read('_site/css/main.css')
css.scan(/@media[^{]*\(max-width:\s*600px\)\s*\{((?:[^{}]*\{[^{}]*\})*)\}/).flatten.each do |rules|
  rules.scan(/([^{}]+)\{([^{}]*)\}/).each do |selectors, declarations|
    if selectors.split(',').map(&:strip).include?('header') && declarations.match?(/\bdisplay:\s*none\b/)
      abort 'The article header disappears at the mobile breakpoint'
    end
  end
end
