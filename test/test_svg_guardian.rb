# frozen_string_literal: true

require "test_helper"

class TestSvgGuardian < Minitest::Test
  def test_it_sanitizes_svgs
    dirty_svg = File.read(File.join(__dir__, "support/files/dirty.xml"))
    clean_svg = File.read(File.join(__dir__, "support/files/clean.xml"))

    assert_equal clean_svg, SvgGuardian.sanitize(dirty_svg)
  end

  def test_it_accepts_binary_strings
    svg = %(<svg xmlns="http://www.w3.org/2000/svg"><text>Café</text></svg>)

    assert_equal SvgGuardian.sanitize(svg), SvgGuardian.sanitize(svg.b)
  end

  def test_it_uses_the_encoding_declared_in_the_file
    svg = %(<?xml version="1.0" encoding="ISO-8859-1"?><svg xmlns="http://www.w3.org/2000/svg"><text>Café</text></svg>)
      .encode("ISO-8859-1")

    assert_includes SvgGuardian.sanitize(svg), "<text>Café</text>"
    assert_includes SvgGuardian.sanitize(svg.b), "<text>Café</text>"
  end

  def test_it_invalid_svg
    invalid_svg = File.read(File.join(__dir__, "support/files/invalid.xml"))
    exception = assert_raises SvgGuardian::SanitizeError do
      SvgGuardian.sanitize(invalid_svg)
    end
    assert_equal "XML parsing error", exception.message
  end
end
