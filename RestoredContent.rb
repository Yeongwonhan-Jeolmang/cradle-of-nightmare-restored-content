#==============================================================================
# ** Restored Content                          Cradle of Nightmare mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Puts back content an update removed, exactly as it was in the
#    November 6 2026 build, into the current version of the game (all of the
#    current version's own fixes and changes stay):
#
#    The Red Trial side quest
#      - Fairy Scale Powder (the item from the Deep Ice) is a real item again.
#        Without this mod the game still hands it out, as a blank item.
#      - The stubborn old sheep is back in the Small Cemetery. Use the powder
#        on it and it falls asleep, opening the way to a small dream ("■■■■■")
#        with the Red Trial outfit in it: an outer layer that dresses Yue
#        Qing in a red hood. The sheep's "Trade" is back too.
#
#    "Dream of ■■■"
#      - The door in the Battlegrounds that "wasn't locked properly" opens
#        again, into the small crystal room behind it.
#        
#==============================================================================

module RestoredContent
  FILE = "Data/RestoredContent.rvdata2"
  SHEEP_MAP, DOOR_MAP = 39, 254
  DREAM, DREAM_ROOM = 450, 453

  # What to patch in (nil if the file isn't there: then the mod does nothing).
  def self.pack
    @pack = (Object.send(:restored_load_data, FILE) rescue false) if @pack.nil?
    @pack || nil
  end

  # Maps added this session (only ones the game itself doesn't have).
  def self.added; @added ||= []; end

  # Lists the restored maps (the ones the game doesn't have, and whose file
  # was copied in).
  def self.patch_infos(infos)
    added.clear
    return unless pack
    pack[:infos].each do |id, info|
      next if infos[id]
      next unless (Object.send(:restored_load_data, sprintf("Data/Map%03d.rvdata2", id)) rescue nil)
      infos[id] = info
      added << id
    end
  end

  def self.restored?(id)
    $data_mapinfos ? added.include?(id) : false
  end

  # The map's events: added under their old numbers (or the next free ones).
  def self.add_event(map, ev)
    ev = Marshal.load(Marshal.dump(ev))
    if map.events[ev.id]
      ev.id = map.events.keys.max + 1
    end
    map.events[ev.id] = ev
  end

  # Tiles: only the ones still as the update left them.
  def self.patch_tiles(map, list)
    list.each do |x, y, z, now, was|
      next unless x < map.data.xsize && y < map.data.ysize
      map.data[x, y, z] = was if map.data[x, y, z] == now
    end
  end

  def self.patch_map(id, map)
    evs = pack[:events][id]
    case id
    when SHEEP_MAP
      return map unless restored?(DREAM)
      evs.each { |ev| add_event(map, ev) }
    when DOOR_MAP
      return map unless restored?(DREAM_ROOM)
      door, way_in = evs
      cur = map.events[door.id]
      return map if cur && cur.pages.map { |pg| pg.list.size } != pack[:stub]   # the game changed it: leave it
      map.events[door.id] = Marshal.load(Marshal.dump(door))
      add_event(map, way_in)
    end
    patch_tiles(map, pack[:tiles][id])
    map
  end

  def self.patch_list(list, obj)
    return unless list && obj
    i = obj.id
    list[i] = obj if list[i].nil? || list[i].name.to_s.empty?
  end
end

alias restored_load_data load_data
def load_data(filename)
  data = restored_load_data(filename)
  pack = RestoredContent.pack
  return data unless pack
  case File.basename(filename.to_s)
  when 'MapInfos.rvdata2'                 then RestoredContent.patch_infos(data)
  when /\A(BT_)?Items\.rvdata2\z/         then RestoredContent.patch_list(data, pack[:item])
  when /\A(BT_)?Armors\.rvdata2\z/        then RestoredContent.patch_list(data, pack[:armor])
  when /\AMap(\d+)\.rvdata2\z/
    id = $1.to_i
    data = RestoredContent.patch_map(id, data) if pack[:events][id]
  end
  data
end
