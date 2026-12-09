use KBNRowsA;
use KBNRowsB;
say KBNOuter.new(x => 1).kbn-added, ' ', KBNUnion.new.kbn-added, ' ', KBNPOuter.new.kbn-added;
