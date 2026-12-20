# Builds the mod's Data folder from an older build's Data folder and the
# current game's:
#   Data/Map450.rvdata2, Data/Map453.rvdata2  the two removed maps, as they were
#   Data/RestoredContent.rvdata2              what RestoredContent.rb patches into
#                                             the current game when it loads
#
#   ruby tools/build.rb OLD_DATA_FOLDER CURRENT_DATA_FOLDER
#
# OLD_DATA_FOLDER is the Nov 6 2026 build's Data folder (the last build with
# the Red Trial side quest), CURRENT_DATA_FOLDER the current game's. Only
# needed when the game changes the maps the mod patches; the script itself
# checks at load time and leaves anything it doesn't recognise alone.
# Plain Ruby, no gems.
require_relative 'rgss_classes'
require 'fileutils'

OLD, CUR = ARGV[0], ARGV[1]
abort "usage: ruby tools/build.rb OLD_DATA_FOLDER CURRENT_DATA_FOLDER" unless OLD && CUR
def raw(dir, f); File.binread(File.join(dir, f)); end
def ld(dir, f); load_rvdata(raw(dir, f)); end

MAPS = [450, 453]                                 # the dream map and "Dream of ■■■"
PATCH = { 39 => [62, 93], 254 => [109, 272] }     # Small Cemetery: the sheep and the passage; Battlegrounds: the door and the way in

old_info = ld(OLD, 'MapInfos.rvdata2')
cur_info = ld(CUR, 'MapInfos.rvdata2')
MAPS.each { |m| abort "map #{m} isn't in the old build" unless old_info[m]; abort "map #{m} is in use in the current game" if cur_info[m] }

out = File.join(__dir__, '..', 'Data')
FileUtils.mkdir_p(out)
pack = { :version => 1, :infos => {}, :events => {}, :tiles => {} }
MAPS.each { |m| f = sprintf('Map%03d.rvdata2', m); File.binwrite(File.join(out, f), raw(OLD, f)); pack[:infos][m] = old_info[m] }   # copied byte for byte
pack[:item] = ld(OLD, 'Items.rvdata2')[367]      # Fairy Scale Powder
pack[:armor] = ld(OLD, 'Armors.rvdata2')[423]    # Red Trial
PATCH.each do |m, ids|
  o = ld(OLD, sprintf('Map%03d.rvdata2', m)); c = ld(CUR, sprintf('Map%03d.rvdata2', m))
  pack[:events][m] = ids.map { |i| o.events[i] }
  t = []
  a, b = o.data, c.data
  a.xsize.times { |x| a.ysize.times { |y| a.zsize.times { |z| t << [x, y, z, b[x, y, z], a[x, y, z]] if a[x, y, z] != b[x, y, z] } } }
  pack[:tiles][m] = t                             # [x, y, layer, tile now, tile then]
  # the current version of the door is a blank stand-in: remember it, so the script only replaces that
  pack[:stub] = c.events[109].pages.map { |pg| pg.list.size } if m == 254 && c.events[109]
end
File.binwrite(File.join(out, 'RestoredContent.rvdata2'), Marshal.dump(pack))
puts "wrote #{File.expand_path(out)}: maps #{MAPS.join(', ')} and RestoredContent.rvdata2 (#{pack[:events].values.map(&:size).inject(:+)} events, #{pack[:tiles].values.map(&:size).inject(:+)} tiles, 2 items)"
