extends Node

@onready var bullet = $bullet
@onready var sword = $sword
@onready var music = $music
@onready var music_title = $musicTitle
@onready var block = $block
@onready var block2 = $block2
@onready var unlock = $unlock
@onready var ooo3 = $ooo3
@onready var oof_e = $oof_e

func play_swing(glob_pos: Vector2):
	var sound_node = [$sword,$sword2,$sword3][randi_range(0,2)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_break(glob_pos: Vector2):
	var sound_node = [$break,$break2,$break3,$break4][randi_range(0,3)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_cling(glob_pos: Vector2):
	var sound_node = [$cling,$cling2,$cling3][randi_range(0,2)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_boom(glob_pos: Vector2):
	var sound_node = [$boom, $boom2, $boom3][randi_range(0,2)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_ooo(glob_pos: Vector2):
	var sound_node = [$ooo, $ooo2][randi_range(0,1)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_sss(glob_pos: Vector2):
	var sound_node = [$sss, $sss2, $sss3][randi_range(0,2)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_fwoot(glob_pos: Vector2):
	var sound_node = [$fwoot, $fwoot2][randi_range(0,1)]
	sound_node.global_position = glob_pos
	sound_node.play()
	
func play_fwoot2(glob_pos: Vector2):
	var sound_node = [$fwoot3, $fwoot4][randi_range(0,1)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_yeet(glob_pos: Vector2):
	var sound_node = [$yeet, $yeet2][randi_range(0,1)]
	sound_node.global_position = glob_pos
	sound_node.play()
	
func play_clong(glob_pos: Vector2):
	var sound_node = [$clong, $clong2, $clong3][randi_range(0,2)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_curse(glob_pos: Vector2):
	var sound_node = [$CURSE, $CURSE2][randi_range(0,1)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_oof(glob_pos: Vector2):
	var sound_node = [$oof, $oof2, $oof3][randi_range(0,2)]
	sound_node.global_position = glob_pos
	sound_node.play()
	
func play_oof_e(glob_pos: Vector2):
	var sound_node = [$oof_e,  $oof_e4, $oof_e3][randi_range(0,2)]
	sound_node.global_position = glob_pos
	sound_node.play()	

func play_slime(glob_pos: Vector2):
	var sound_node = [$slime, $slime2, $slime3][randi_range(0,2)]
	sound_node.global_position = glob_pos
	sound_node.play()

func play_yippie(glob_pos: Vector2):
	var sound_node = [$yippie, $yippie2, $yippie3, $yippie4, $yippie5][randi_range(0,4)]
	sound_node.global_position = glob_pos
	sound_node.play()
	
func play_note(idx: int):
	$note.pitch_scale = (float(idx))/10*4 +0.01
	if Globals.player_node:
		$note.global_position = Globals.player_node.global_position
	$note.play()
	
func play_title_music():
	if music.playing:
		music.stop()
	if !music_title.playing:
		music_title.play()
		
func play_game_music():
	if music_title.playing:
		music_title.stop()
	if !music.playing:
		music.play()
