extends Window

const AUTHORS: PackedStringArray = [
	"20kdc",
	"Aaron Franke (aaronfranke)",
	"AbhinavKDev (abhinav3967)",
	"Akane Angèle (AkaneAngele)",
	"alikin12",
	"AlphinAlbukhari",
	"AlRado",
	"Anaminus",
	"Andreev Andrei",
	"Arron Washington (radicaled)",
	"Arthurmtro",
	"ArthyChaux",
	"azagaya",
	"Álex Román Núñez (EIREXE)",
	"ballerburg9005",
	"Bartkk",
	"BrotherShort",
	"CheetoHead (greusser)",
	"Christos Tsoychlakis (ChrisTs8920)",
	"Clara Hobbs (Ratfink)",
	"danielnaoexiste",
	"Darshan Phaldesai (luiq54)",
	"dasimonde",
	"Dávid Gábor BODOR (dragonfi)",
	"donte5405",
	"Fayez Akhtar (Variable)",
	"Fran02X",
	"Gamespleasure",
	"GrantMoyer",
	"gschwind",
	"Hamster5295",
	"Haoyu Qiu (timothyqiu)",
	"Hugo Locurcio (Calinou)",
	"huskee",
	"Igor Santarek (jegor377)",
	"Ivan Kruger (haythamnikolaidis)",
	"Jeremy Behreandt (behreajj)",
	"João Vitor (dev-joaovitor)",
	"John Jerome Romero (Wishdream)",
	"Joseph Demarest",
	"JumpJetAvocado",
	"Kawan Weege (Dwahgon)",
	"kevinms",
	"Kiisu-Master",
	"Kinwailo",
	"kleonc",
	"KyleVilme",
	"Laurenz Reinthaler (Schweini07)",
	"Luciano Leão",
	"magley",
	"makinori",
	"Marco Galli (Gaarco)",
	"Mariano Semelman (msemelman)",
	"Marquis Kurt (alicerunsonfedora)",
	"Martin Novák (novhack)",
	"Martin Zabinski (Martin1991zab)",
	"Matheus Pesegoginski (MatheusPese)",
	"Matteo Piovanelli (MatteoPiovanelli-Laser)",
	"Matthew Paul (matthewpaul-us)",
	"Michael Alexsander (YeldhamDev)",
	"mrtripie",
	"nicejammer",
	"Olof Knight (InsaneAwesomeTony)",
	"PinyaColada",
	"Qmaker-programmer",
	"Rémi Verschelde (akien-mga)",
	"rob-a-bolton",
	"RorotoSic",
	"sapient_cogbag",
	"Silent Orb (silentorb)",
	"SjamesE",
	"SOS1",
	"Spencer Beckwith (spencerjbeckwith)",
	"Subhang Nanduri (SbNanduri)",
	"TheLsbt",
	"THWLF",
	"Vaibhav Kubre (kubre)",
	"Vance Palacio (vanceism7)",
	"VernalUmbrella",
	"vibrant-reindeer",
	"Vriska Weaver (henlo-birb)",
	"williamchange",
	"zibetnu",
]

const TRANSLATORS_DICTIONARY := {
	"Emmanouil Papadeas (Overloaded)": ["Greek"],
	"huskee": ["Greek"],
	"Lena Louloudaki (Soliscital)": ["Greek"],
	"Hugo Locurcio (Calinou)": ["French"],
	"blackjoker77777": ["French"],
	"Yoshiip (myoshipro)": ["French"],
	"Iorvethe": ["French"],
	"Paul Coral (lepaincestbon)": ["French"],
	"RED (REDOOO)": ["French"],
	"Aidan Olsen (PossiblyAShrub)": ["French"],
	"Jean-Loup Macarit (leyk973)": ["French"],
	"Lulullia (lulullia902)": ["French"],
	"Anne Onyme 017 (Anne17)": ["French"],
	"Nicolas.C (nico57c)": ["French"],
	"EGuillemot": ["French"],
	"Roroto Sic (Roroto_Sic)": ["French"],
	"ninjdai": ["French"],
	"celeste tollec (celeste73-t)": ["French"],
	"Nino Keravel (riioze)": ["French"],
	"Schweini07": ["German"],
	"Martin Zabinski (Martin1991zab)": ["German"],
	"Manuel (DrMoebyus)": ["German"],
	"Dominik K. (mezotv)": ["German"],
	"alikin12": ["German"],
	"Poolitzer": ["German"],
	"Michael (michi-onl)": ["German"],
	"Dawid Niedźwiedzki (tiritto)": ["Polish"],
	"Serhiy Dmytryshyn (dies)": ["Polish"],
	"Igor Santarek (jegor377)": ["Polish"],
	"RainbowP": ["Polish"],
	"Michał (molters.tv)": ["Polish"],
	"Dandailo": ["Polish"],
	"makabeus": ["Polish"],
	"Donda": ["Polish"],
	"Piotr Kostrzewski (piotrkostrzewski)": ["Polish"],
	"Krylan (Krylann)": ["Polish"],
	"Karol Haliński (HalinSky)": ["Polish"],
	"Tmpod": ["Portuguese"],
	"Pastel de N4ta (N4ta)": ["Portuguese"],
	"Michael Alexsander (YeldhamDev)": ["Brazilian Portuguese"],
	"Cedulio Cezar (ceduliocezar)": ["Brazilian Portuguese"],
	"Alexandre Oliveira (rockytvbr)": ["Brazilian Portuguese"],
	"IagoAndrade": ["Brazilian Portuguese"],
	"chacal_exodius": ["Brazilian Portuguese"],
	"Lucas Santiago (lu.santi.oli)": ["Brazilian Portuguese"],
	"TheNoobPro44": ["Brazilian Portuguese"],
	"DippoZz": ["Brazilian Portuguese"],
	"Luciano Salomoni (LucianoSalomoni)": ["Brazilian Portuguese"],
	"Carlos A. G. Silva (CarloSilva)": ["Brazilian Portuguese"],
	"Vitor Gabriel (Ranbut)": ["Brazilian Portuguese"],
	"Geraldo PMJ (geraldopmj)": ["Brazilian Portuguese"],
	"snorring_parrot": ["Brazilian Portuguese"],
	"iLeonardito (iLeoww)": ["Brazilian Portuguese"],
	"Heliana Moreira (helimoreira)": ["Brazilian Portuguese"],
	"Jhonatan Mello de Oliveira Milheiros (-Mello-)": ["Brazilian Portuguese"],
	"Waleson Melo (waleson-melo)": ["Brazilian Portuguese"],
	"Felipe Arruda (felipemiguel)": ["Brazilian Portuguese"],
	"Andreev Andrei": ["Russian"],
	"ax trifonov (ax34)": ["Russian"],
	"Artem (blinovartem)": ["Russian"],
	"Иван Соколов (SokoL1337)": ["Russian"],
	"Daniil Belyakov (ermegil)": ["Russian"],
	"Elijah Fronzak (pincetgore)": ["Russian"],
	"toxidcheckery": ["Russian"],
	"POCAT228": ["Russian"],
	"Кирилл Ванин (Arizulu)": ["Russian"],
	"m1xim4ik (m1xim4ik.1)": ["Russian"],
	"stomleny_cmok": ["Russian", "Ukrainian"],
	"Bohdan Matviiv (BodaMat)": ["Ukrainian"],
	"Ruslan Hryschuk (kifflow)": ["Ukrainian"],
	"Dmitry D (homecraft)": ["Ukrainian"],
	"Misha Dyshlenko (lony_official)": ["Ukrainian"],
	"Kinwailo": ["Chinese Traditional"],
	"曹恩逢 (SiderealArt)": ["Chinese Traditional"],
	"Aden Pun (adenpun2000)": ["Chinese Traditional"],
	"NoahsarkTaiwan": ["Chinese Traditional"],
	"EarthlyEric (EarthlyEric6)": ["Chinese Traditional"],
	"jy (jyIntrovert)": ["Chinese Traditional"],
	"陳義昇（ㄚ昇） (love80312)": ["Chinese Traditional"],
	"Chenxu Wang": ["Chinese Simplified"],
	"Catherine Yang (qzcyyw13)": ["Chinese Simplified"],
	"王晨旭 (wcxu21)": ["Chinese Simplified"],
	"Haruka Kasugano (Kasugano_0)": ["Chinese Simplified"],
	"Peerin (Mrsjh)": ["Chinese Simplified"],
	"ppphp": ["Chinese Simplified"],
	"lxhzzy06": ["Chinese Simplified"],
	"Mozt": ["Chinese Simplified"],
	"OuO": ["Chinese Simplified"],
	"Jared (Ja34)": ["Chinese Simplified"],
	"Marco Galli (Gaarco)": ["Italian"],
	"StarFang208": ["Italian"],
	"Damiano Guida (damiano.guida22)": ["Italian"],
	"albano battistella (albanobattistella)": ["Italian"],
	"Mattia Castorino (Mattness)": ["Italian"],
	"TM (-TM-)": ["Italian"],
	"Azagaya VJ (azagaya.games)": ["Spanish"],
	"Lilly And (KatieAnd)": ["Spanish"],
	"UncleFangs": ["Spanish"],
	"foralistico": ["Spanish"],
	"Jaime Arancibia Soto": ["Spanish", "Catalan"],
	"Jose Callejas (satorikeiko)": ["Spanish"],
	"Javier Ocampos (Leedeo)": ["Spanish"],
	"Art Leeman (artleeman)": ["Spanish"],
	"DevCentu": ["Spanish"],
	"Nunnito Nevermind (Nunnito)": ["Spanish"],
	"_LuJaimes (Hannd)": ["Spanish"],
	"Aleklons16 (Aleklons)": ["Spanish"],
	"linux_user_mx": ["Spanish"],
	"Quetzalcoutl (QuetzalcoutlDev)": ["Spanish"],
	"Santiago (Zhamty)": ["Spanish"],
	"Jesus Lavado (jess_lav)": ["Spanish"],
	"Alejandro Moctezuma (AlejandroMoc)": ["Spanish"],
	"Dereck Sempai (FinnRonan)": ["Spanish"],
	"Alex (AnSpanishTranslator)": ["Spanish"],
	"Hugo (Hugoglyph)": ["Spanish"],
	"Seifer23": ["Catalan"],
	"Joel García Cascalló (jocsencat)": ["Catalan"],
	"Dracks": ["Catalan"],
	"Agnis Aldiņš (NeZvers)": ["Latvian"],
	"Edgars Korns (Eddy11)": ["Latvian"],
	"Teashrock": ["Esperanto"],
	"/dev/urandom": ["Esperanto"],
	"Blend_Smile": ["Indonesian"],
	"NoahParaduck": ["Indonesian"],
	"Channeling": ["Indonesian"],
	"heydootdoot": ["Indonesian"],
	"elidelid": ["Indonesian"],
	"Martin Novák (novhack)": ["Czech"],
	"Lullius": ["Norwegian Bokmål"],
	"Aninus Partikler (aninuscsalas)": ["Hungarian"],
	"Gilbike": ["Hungarian"],
	"jaehyeon1090": ["Korean"],
	"sfun_G": ["Korean"],
	"랄이 (lalicraft)": ["Korean"],
	"KripC2160": ["Korean", "Japanese"],
	"daisuke osada (barlog)": ["Japanese"],
	"Motomo.exe": ["Japanese"],
	"hebekeg": ["Japanese"],
	"nihongo-helper0119": ["Japanese"],
	"M. Gabriel Lup": ["Romanian"],
	"Robert Banks (robert-banks)": ["Romanian", "Polish"],
	"ANormalKnife": ["Turkish"],
	"kmsecer": ["Turkish"],
	"Rıdvan SAYLAR": ["Turkish"],
	"latbat58": ["Turkish"],
	"M Buhari Horoz (Sorian01)": ["Turkish"],
	"br.bahrampour": ["Turkish"],
	"gegekyz": ["Turkish"],
	"Vancat": ["Turkish"],
	"Ferhat Geçdoğan (ferhatgec)": ["Turkish"],
	"designy": ["Turkish"],
	"libre ajans (libreajans)": ["Turkish"],
	"Sabri Ünal (yakushabb)": ["Turkish"],
	"Lucifer25x": ["Turkish"],
	"izan (i.zan)": ["Turkish"],
	"cosmichead": ["Turkish"],
	"Alkan K. (alkankim)": ["Turkish"],
	"irish Man (Psiklet54)": ["Turkish"],
	"CaelusV": ["Danish"],
	"Jonas Vejlin (jonas.vejlin)": ["Danish"],
	"Cat (cultcats)": ["Danish"],
	"cat (catsnote)": ["Danish"],
	"SOS1": ["Thai"],
	"GGIEnrike":
	[
		"Romanian",
		"French",
		"German",
		"Italian",
		"Portuguese",
		"Serbian (Cyrillic)",
		"Brazilian Portuguese"
	],
}

const DONORS: PackedStringArray = [
	"Astropulse",
	"Hugo Locurcio (Calinou)",
	"Roninpawn",
	"Benedikt",
	"Jérôme P.",
	"Jonas Rudlang",
	"Mike King",
	"mixhi"
]

@export_multiline var licenses: PackedStringArray
var godot_licenses: PackedStringArray

@onready var credits: HSplitContainer = $AboutUI/Credits
@onready var groups: Tree = $AboutUI/Credits/Groups
@onready var authors_container: VBoxContainer = $AboutUI/Credits/Authors
@onready var donors_container: VBoxContainer = $AboutUI/Credits/Donors
@onready var translators_container: VBoxContainer = $AboutUI/Credits/Translators
@onready var license_container: VBoxContainer = %PixeloramaLicense
@onready var godot_licenses_container: VBoxContainer = %GodotLicenses
@onready var third_party_licenses_container: VBoxContainer = %ThirdPartyLicenses
@onready var authors: Tree = $AboutUI/Credits/Authors/AuthorTree
@onready var donors: Tree = $AboutUI/Credits/Donors/DonorTree
@onready var translators: Tree = $AboutUI/Credits/Translators/TranslatorTree
@onready var godot_license_tabs: TabBar = %GodotLicenses/GodotLicenseTabs
@onready var godot_license_text: TextEdit = %GodotLicenses/GodotLicenseText
@onready var third_party_license_tabs: TabBar = %ThirdPartyLicenses/ThirdPartyLicenseTabs
@onready var third_party_license_text: TextEdit = %ThirdPartyLicenses/ThirdPartyLicenseText
@onready
var pixelorama_slogan: Label = $AboutUI/IconsButtons/SloganAndLinks/VBoxContainer/PixeloramaSlogan
@onready var copyright_label: Label = $AboutUI/Copyright


func _ready() -> void:
	pixelorama_slogan.label_settings.font_color = get_theme_color(&"font_color", &"Label")
	copyright_label.label_settings.font_color = get_theme_color(&"font_color", &"Label")
	create_donors()
	for godot_license in Engine.get_copyright_info():
		godot_license_tabs.add_tab(godot_license.name)
		var license_text: String = godot_license.name + "\n\n"
		for part in godot_license.parts:
			license_text += "Files:\n"
			for file in part.files:
				license_text += "\t" + file + "\n"
			for copyright in part.copyright:
				license_text += "© " + copyright + "\n"
			var license_name: String = part.get("license", "")
			license_text += "License: " + license_name + "\n\n"
			for license in Engine.get_license_info():
				if license in license_name:
					license_text += Engine.get_license_info()[license] + "\n\n"
		godot_licenses.append(license_text)
	godot_license_text.text = godot_licenses[0]

	third_party_license_tabs.add_tab("Keychain")
	third_party_license_tabs.add_tab("Roboto font")
	third_party_license_tabs.add_tab("Dockable Container")
	third_party_license_tabs.add_tab("aimgio")
	third_party_license_tabs.add_tab("godot-gdgifexporter")
	third_party_license_tabs.add_tab("cleanEdge")
	third_party_license_tabs.add_tab("OmniScale")
	third_party_license_tabs.add_tab("Material Maker")
	third_party_license_tabs.add_tab("gd-obj")
	third_party_license_text.text = licenses[0]


func _notification(what: int) -> void:
	if not is_instance_valid(pixelorama_slogan):
		return
	if what == NOTIFICATION_THEME_CHANGED:
		pixelorama_slogan.label_settings.font_color = get_theme_color(&"font_color", &"Label")
		copyright_label.label_settings.font_color = get_theme_color(&"font_color", &"Label")


func _on_about_to_popup() -> void:
	title = tr("About Pixelorama") + " " + Global.current_version

	var groups_root := groups.create_item()
	#var developers_button := groups.create_item(groups_root)
	var authors_button := groups.create_item(groups_root)
	var donors_button := groups.create_item(groups_root)
	var translators_button := groups.create_item(groups_root)
	var license_button := groups.create_item(groups_root)
	var godot_license_button := groups.create_item(groups_root)
	var third_party_licenses_button := groups.create_item(groups_root)
	authors_button.set_text(0, "  " + tr("Authors"))
	# We use metadata to avoid being affected by translations
	authors_button.set_metadata(0, "Authors")
	authors_button.select(0)
	donors_button.set_text(0, "  " + tr("Donors"))
	donors_button.set_metadata(0, "Donors")
	translators_button.set_text(0, "  " + tr("Translators"))
	translators_button.set_metadata(0, "Translators")
	license_button.set_text(0, "  " + tr("License"))
	license_button.set_metadata(0, "License")
	godot_license_button.set_text(0, "  " + tr("Godot Licenses"))
	godot_license_button.set_metadata(0, "Godot Licenses")
	third_party_licenses_button.set_text(0, "  " + tr("Third-party Licenses"))
	third_party_licenses_button.set_metadata(0, "Third-party Licenses")

	create_authors()
	create_translators()


func _on_visibility_changed() -> void:
	if visible:
		return
	groups.clear()
	authors.clear()
	translators.clear()
	Global.dialog_open(false)


func _on_groups_item_selected() -> void:
	for child in credits.get_children():
		if child != groups:
			child.visible = false

	var selected: String = groups.get_selected().get_metadata(0)
	if "Authors" in selected:
		authors_container.visible = true
	elif "Donors" in selected:
		donors_container.visible = true
	elif "Translators" in selected:
		translators_container.visible = true
	elif "Godot Licenses" in selected:
		godot_licenses_container.visible = true
	elif "Third-party Licenses" in selected:
		third_party_licenses_container.visible = true
	elif "License" in selected:
		license_container.visible = true


func _on_website_pressed() -> void:
	OS.shell_open("https://www.pixelorama.org/")


func _on_github_pressed() -> void:
	OS.shell_open("https://github.com/Orama-Interactive/Pixelorama")


func create_donors() -> void:
	var donors_root := donors.create_item()
	for donor in DONORS:
		donors.create_item(donors_root).set_text(0, "  " + donor)


func create_authors() -> void:
	var author_root := authors.create_item()
	authors.create_item(author_root).set_text(
		0, "  Emmanouil Papadeas (Overloaded) - " + tr("Lead Developer")
	)
	authors.create_item(author_root).set_text(0, "  John Nikitakis (Erevos) - " + tr("UI Designer"))
	for author in AUTHORS:
		authors.create_item(author_root).set_text(0, "  " + author)


func create_translators() -> void:
	var translators_root := translators.create_item()
	var translator_list := TRANSLATORS_DICTIONARY.keys()
	for translator in translator_list:
		var languages: Array = TRANSLATORS_DICTIONARY[translator]
		var language_string: String = tr(languages[0])
		for i in range(1, languages.size()):
			if i == languages.size() - 1:
				language_string += " %s %s" % [tr("and"), tr(languages[i])]
			else:
				language_string += ", %s" % [tr(languages[i])]

		var text := "  %s - %s" % [translator, language_string]
		translators.create_item(translators_root).set_text(0, text)


func _on_close_requested() -> void:
	hide()


func _on_godot_license_tabs_tab_changed(tab: int) -> void:
	if tab >= godot_licenses.size():
		return
	godot_license_text.text = godot_licenses[tab]


func _on_third_party_license_tabs_tab_changed(tab: int) -> void:
	third_party_license_text.text = licenses[tab]
