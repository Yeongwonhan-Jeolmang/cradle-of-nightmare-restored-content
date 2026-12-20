# Just enough of RPG Maker VX Ace's data classes to read and write its .rvdata2
# files with plain Ruby (any version), for tools/build.rb.

# Every RPG:: class (RPG::Map, RPG::Event::Page::Condition, ...) is made the
# first time a file names it; its fields read like the game's (map.events).
class GameObject
  def method_missing(n, *a)
    return instance_variable_set("@#{n.to_s.chomp('=')}", a[0]) if n.to_s.end_with?('=')
    iv = "@#{n.to_s.chomp('?')}"
    instance_variable_defined?(iv) ? instance_variable_get(iv) : super
  end
  def respond_to_missing?(n, p = false); instance_variable_defined?("@#{n.to_s.chomp('?').chomp('=')}") || super; end
end
module RPG; end

def load_rvdata(bytes)
  Marshal.load(bytes)
rescue ArgumentError => e
  name = e.message[/undefined class\/module (\S+)/, 1] or raise
  parent = Object
  name.split('::').each { |part| parent = parent.const_defined?(part, false) ? parent.const_get(part) : parent.const_set(part, Class.new(GameObject)) }
  retry
end

# The three classes the game stores in its own binary form. Tone and Color
# are kept byte for byte; Table (map tiles) can be read.
class Tone;  def self._load(s); o = allocate; o.instance_variable_set(:@raw, s); o; end; def _dump(l); @raw; end; end
class Color; def self._load(s); o = allocate; o.instance_variable_set(:@raw, s); o; end; def _dump(l); @raw; end; end
class Table
  attr_reader :xsize, :ysize, :zsize
  def self._load(s)
    t = allocate
    _, x, y, z, n = s.unpack('l5')
    t.instance_variable_set(:@xsize, x); t.instance_variable_set(:@ysize, y); t.instance_variable_set(:@zsize, z)
    t.instance_variable_set(:@data, s[20, n * 2].unpack('s*'))
    t
  end
  def [](x, y = 0, z = 0); @data[x + y * @xsize + z * @xsize * @ysize]; end
end
