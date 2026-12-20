# Tests for Restored Content, run on the script pack's game emulator
# (cradle-of-nightmare-scripts, debug-dev\emu): the restored items and maps,
# the Red Trial side quest played through, the Battlegrounds door and its
# room, and that it never overwrites anything the game uses.
#
#   ruby tests/restored_test.rb          -> game + this mod
#   ruby tests/restored_test.rb all      -> game + every mod in the pack + this mod
#
# It looks for the script pack checked out next to this repository
# (..\cradle-of-nightmare-scripts); set CON_EMU to its debug-dev\emu folder
# otherwise. The emulator needs the game too: see its README (CON_GAME).
EMU = File.expand_path(ENV['CON_EMU'] || File.join(__dir__, '..', '..', 'cradle-of-nightmare-scripts', 'debug-dev', 'emu'))
abort "The script pack's emulator wasn't found at #{EMU} (set CON_EMU)" unless File.exist?(File.join(EMU, 'harness.rb'))
require File.join(EMU, '..', 'config')
MOD = File.expand_path(File.join(__dir__, '..', 'RestoredContent.rb'))
with_mods = ARGV.delete('all')
ARGV.replace((with_mods ? Cfg::SLOTS.map { |_, f| Cfg.mod(f) }.select { |f| File.exist?(f) } : []) + [MOD]) if ARGV.empty?
# its Data files go where the game reads Data from (the emulator's work folder), as installing does
require 'fileutils'
MOD_DATA = Dir[File.join(__dir__, '..', 'Data', '*.rvdata2')]
FileUtils.mkdir_p(File.join(Cfg::WORK, 'Data'))
MOD_DATA.each { |f| FileUtils.cp(f, File.join(Cfg::WORK, 'Data')) }
def remove_mod_data; MOD_DATA.each { |f| FileUtils.rm_f(File.join(Cfg::WORK, 'Data', File.basename(f))) }; end
require File.join(EMU, 'harness')
R = RestoredContent

# Runs an event page the way the map would, answering choices with `pick`.
def play(list, event_id, pick = 0)
  map_scene unless SceneManager.scene.respond_to?(:spriteset) && SceneManager.scene.spriteset
  it = Game_Interpreter.new
  it.setup(list, event_id)
  600.times do
    # no sprites here: balloons and animations end at once, and characters move
    ([$game_player] + $game_map.events.values).each { |c| c.balloon_id = 0; c.animation_id = 0; (c.update rescue nil) }
    it.update
    if $game_message.busy?
      $game_message.choice_proc.call(pick) if $game_message.choice? && $game_message.choice_proc
      $game_message.clear
    end
    $game_player.perform_transfer if $game_player.transfer?
    break unless it.running?
  end
  it
end
def page_now(ev); ev.find_proper_page rescue ev.instance_variable_get(:@page); end

# ---- the data
check "it comes with its three data files (#{MOD_DATA.map { |f| File.basename(f) }.join(', ')})", MOD_DATA.map { |f| File.basename(f) }.sort == %w[Map450.rvdata2 Map453.rvdata2 RestoredContent.rvdata2]
check "Fairy Scale Powder is an item again", $data_items[367].name == "Fairy Scale Powder" && $data_items[367].description.include?("sleep")
check "Red Trial is an outfit again (it changes the walking sprite)", $data_armors[423].name == "Red Trial" && $data_armors[423].note.include?("乐晴-蕾克")
sheet = File.join(__dir__, '..', 'Graphics', 'Characters', '乐晴-蕾克.png')
check "...and its sprite comes with the mod (a sheet of 8 characters, 32x52 frames)", File.exist?(sheet) && File.binread(sheet, 24)[16, 8].unpack('N2') == [384, 416]
check "the two maps are listed", $data_mapinfos[450] && $data_mapinfos[453] && $data_mapinfos[450].parent_id == 39 && $data_mapinfos[453].parent_id == 254
m450 = load_data("Data/Map450.rvdata2"); m453 = load_data("Data/Map453.rvdata2")
check "the dream and the crystal room load (#{m450.events.size} and #{m453.events.size} events)", m450.events.size == 32 && m453.events.size == 8
check "the Deep Ice still hands out the powder", load_data("Data/Map447.rvdata2").events[16].pages[0].list.any? { |c| c.code == 126 && c.parameters[0] == 367 }
m39 = load_data("Data/Map039.rvdata2"); m254 = load_data("Data/Map254.rvdata2")
sheep = m39.events.values.find { |e| e.name == "羊" && [e.x, e.y] == [17, 12] }
check "the sheep is back in the Small Cemetery, with the way past it", sheep && m39.events.values.any? { |e| [e.x, e.y] == [17, 11] && e.pages.any? { |pg| pg.list.any? { |c| c.code == 201 && c.parameters[1] == 450 } } }
check "the cemetery's other events are untouched (#{m39.events.size})", m39.events.size == 143
check "the tiles around them are as they were (#{R.pack[:tiles].values.map(&:size).inject(:+)})", { 39 => m39, 254 => (m254 = load_data("Data/Map254.rvdata2")) }.all? { |id, m| R.pack[:tiles][id].all? { |x, y, z, now, was| m.data[x, y, z] == was } }
check "the Battlegrounds door opens again", m254.events[109].pages.size == 2 && m254.events.values.any? { |e| e.pages.any? { |pg| pg.list.any? { |c| c.code == 201 && c.parameters[1] == 453 } } }

# ---- the Red Trial side quest, played
$game_party.gain_item($data_items[367], 1)
$game_map.setup(39); $game_player.moveto(17, 13); $game_player.set_direction(8)   # facing the sheep, as when talking to it
ev = $game_map.events[sheep.id]
play(ev.list, ev.id, 0)
check "using the powder on the sheep: it's used up and the sheep falls asleep", $game_party.item_number($data_items[367]) == 0 && $game_switches[298]
$game_map.refresh
ev = $game_map.events[sheep.id]
$game_player.set_direction(8)
play(ev.list, ev.id)
check "...it moves out of the way", $game_switches[297]
$game_map.refresh
way = $game_map.events.values.find { |e| [e.x, e.y] == [17, 11] && e.list && e.list.any? { |c| c.code == 201 } }
check "...and the way past it opens", way
play(way.list, way.id) if way
check "...into the dream", $game_map.map_id == 450
flame = $game_map.events[18]
play(flame.list, 18)
check "the flame gives Red Trial", $game_party.has_item?($data_armors[423], true)
a = $game_party.members[0]
a.change_equip(($data_armors[423].etype_id rescue 3), $data_armors[423]) rescue nil
check "wearing it dresses Yue Qing in the red hood (#{a.character_name})", a.equips.include?($data_armors[423]) && (a.character_name == "乐晴-蕾克" || $game_player.character_name == "乐晴-蕾克")
out = $game_map.events[15]
play(out.list, 15)
check "walking out leads back to the Small Cemetery", $game_map.map_id == 39

# trading with the sheep, without the powder
$game_switches[298] = $game_switches[297] = false
$game_party.gain_gold(20000)
$game_map.setup(39); $game_map.refresh
ev = $game_map.events[sheep.id]
g = $game_party.gold
map_scene
play(ev.list, ev.id, 0)
check "without the powder the sheep offers its trade (#{SceneManager.scene.class})", SceneManager.scene.is_a?(Scene_Shop) || SceneManager.instance_variable_get(:@scene).is_a?(Scene_Shop)

# ---- "Dream of ■■■"
map_scene
$game_map.setup(254); $game_player.moveto(33, 47); $game_player.set_direction(8)
door = $game_map.events[109]
play(door.list, 109)
check "the door opens", $game_self_switches[[254, 109, "A"]]
$game_map.refresh
inside = $game_map.events.values.find { |e| e.list && e.list.any? { |c| c.code == 201 && c.parameters[1] == 453 } }
play(inside.list, inside.id) if inside
check "...into the crystal room", $game_map.map_id == 453
$game_player.set_direction(2)
back = $game_map.events[12]
play(back.list, 12)
check "...and back out to the Battlegrounds", $game_map.map_id == 254

# ---- safety
check "it only fills empty slots: an item the game uses is left alone", (R.patch_list(l = [nil, RPG::Item.new.tap { |i| i.id = 1; i.name = "Real" }], RPG::Item.new.tap { |i| i.id = 1; i.name = "Old" }); l[1].name == "Real")
infos = { 450 => RPG::MapInfo.new }
R.patch_infos(infos)
check "a map number the game uses is left alone (and its sheep isn't added)", !R.added.include?(450) && R.added.include?(453)
saved = R.instance_variable_get(:@pack)
R.instance_variable_set(:@pack, false)
check "without its data files it does nothing", load_data("Data/Items.rvdata2")[367].name.empty? && load_data("Data/MapInfos.rvdata2")[450].nil?
R.instance_variable_set(:@pack, saved)
remove_mod_data
finish
