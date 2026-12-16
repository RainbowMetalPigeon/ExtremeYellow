_DaisyInitialText::
	text "Hi <PLAYER>!"
	line "<RIVAL> is out at"
	cont "Gramps' lab."

	para "Since our parents"
	line "disappeared, they"
	cont "closed off quite"
	cont "a lot..."

	para "On top of that,"
	line "Gramps' condition"
	cont "is worsening, and"
	cont "<RIVAL> is"
	cont "suffering so"
	cont "much."

	para "...sorry, I didn't"
	line "mean to be so"
	cont "gloomy and"
	cont "depressive."

	para "Though, the more I"
	line "try to help them,"
	cont "the more they"
	cont "push me away..."
	cont "Maybe you can"
	cont "support them"
	cont "somehow?"
	done

_DaisyOfferMapText::
	text "Gramps entrusted"
	line "you with a big"
	cont "quest, right?"

	para "Hehe, I know"
	line "because <RIVAL>"
	cont "told me to not"
	cont "help you..."
	cont "Here, you can"
	cont "have this!"

	para "It will be our"
	line "little secret!"
	prompt

_DaisyPostGiveMapText::
	text "And... please, try"
	line "to not mind"
	cont "<RIVAL>'s"
	cont "attitude, they're"
	cont "not really mad at"
	cont "you."

	para "The worse Gramps'"
	line "condition gets,"
	cont "the more <RIVAL>"
	cont "gets moody and"
	cont "grumpy."

	para "They... I don't"
	line "think <RIVAL>"
	cont "understands all"
	cont "that is going on,"
	cont "and they hide"
	cont "pain and"
	cont "confusion under a"
	cont "mask of arrogance"
	cont "and fake"
	cont "self-confidence..."
	done

_GotMapText::
	text "<PLAYER> got a"
	line "@"
	text_ram wStringBuffer
	text "!@"
	text_end

_DaisyBagFullText::
	text "You have too much"
	line "stuff with you."
	done

_BluesHouseTownMapText:: ; edited
	text "A map of KANTO!"
	line "...Would be nice"
	cont "to have it, eh?"
	done

; new, for the Mega Stone's Clues ------------

_BluesHouseClues_Intro::
	text "Hey, now that I"
	line "think about it, I"
	cont "may have another"
	cont "something that"
	cont "may be helpful in"
	cont "your quest..."

	para "...or maybe not."
	line "The point is that"
	cont "I don't really"
	cont "know what..."
	cont "they are?"

	para "As you probably"
	line "know, I have a"
	cont "passion for"
	cont "cartography."
	cont "Which is exactly"
	cont "the reason why I"
	cont "had such cool"
	cont "maps of KANTO"
	cont "around, eheh."

	para "Anyway! While I"
	line "was doing some"
	cont "researche, I"
	cont "stumbled upon"
	cont "these cryptic"
	cont "messages."

	para "Long story short,"
	line "they all seem to"
	cont "refer to some"
	cont "kind of treasure,"
	cont "or something of"
	cont "that sort..."

	para "I can't really"
	line "tell you much"
	cont "more, as the"
	cont "sources were"
	cont "obscure."
	prompt

_BluesHouseClues_IntroShort::
	text "Welcome back!"
	line "How's your"
	cont "adventure going?"

	para "Hopefully you'll"
	line "be able to"
	cont "discover all the"
	cont "treasures,"
	cont "whatever they"
	cont "are, hinted by"
	cont "the documents I"
	cont "found!"
;	xxxx "123456789012345678"
	prompt

_BluesHouseClues_Question::
	text "What clue would"
	line "you like to hear"
	cont "about?"
	done

_BluesHouseClues_Outro::
	text "Come back and ask"
;	xxxx "123456789012345678"
	line "me any time you"
	cont "want to hear"
	cont "the clues again!"
	done

_BluesHouseClues_Clue1::
	text "ORIGINS"
	prompt

_BluesHouseClues_Clue2::
	text "DIGGY DIGGY HOLE"
	line "L-U-U-U-U-R-"
	cont "L-U-L-L-D-L-"
	cont "L-L-U-R-L-L."
	prompt

_BluesHouseClues_Clue3::
	text "In the WONDERful"
	line "projection of the"
	cont "ORIGINal one."
	prompt

_BluesHouseClues_Clue4::
	text "REMOTE & ISOLATED"
	line "Do what you want"
	cont "cause you're free"
	cont "3 W"
	cont "11 N"
	cont "4 W"
	cont "12 N"
	cont "21 W"
	cont "2 S"
	cont "6 W"
	cont "20 S"
	cont "5 E"
	cont "6 S"
	cont "5 E"
	cont "2 N"
	prompt

_BluesHouseClues_Clue5::
	text "The forgotten"
	line "corner of"
	cont "the root of"
	cont "everything."
	prompt

_BluesHouseClues_Clue6::
	text "FLY, YOU FOOLS!"
	prompt

_BluesHouseClues_AfterMissingno::
	text "<PLAYER>!"

	para "How did you manage"
	line "to rescue my"
	cont "parents?!"

	para "You have my"
	line "eternal"
	cont "gratitude!"

	para "And not"
	line "just that!"
	cont "Look at <RIVAL>"
	cont "and Gramps!"
	cont "I haven't seen"
	cont "them so happy"
	cont "in years!"
	done

_BluesHouseBlueText::
	text "<PLAYER>!"

	para "I... you..."

	para "...thank you."
	line "Thank you so"
	cont "much."

	para "I want to thank"
	line "you more than I'm"
	cont "able, but also"
	cont "apologize until"
	cont "the end of times"
	cont "for how I treated"
	cont "you recently."

	para "I told you so many"
	line "horrible things"
	cont "that I now regret"
	cont "so deeply, and"
	cont "yet you brought"
	cont "me the best gift"
	cont "I could have"
	cont "never hoped for."

	para "You... you're"
	line "amazing."

	para "Thanks, thanks"
	line "forever."
	done

_BluesHouseBluesDadText::
	text "<PLAYER>!"

	para "I... I have no"
	line "words to express"
	cont "my gratitude."

	para "You saved us all"
	line "from an eternity"
	cont "of hell."

	para "The years in"
	line "that... glitched"
	cont "BOX... are a"
	cont "fuzzy fog of"
	cont "horror."

	para "I had no hope"
	line "whatsoever to"
	cont "ever be reunited"
	cont "with my family,"
	cont "and yet you"
	cont "rescued us all!"

	para "Thanks, thanks"
	line "so so so much."
	done

_BluesHouseBluesMomText::
	text "<PLAYER>!"

	para "I cannot believe"
	line "it! You saved me,"
	cont "my husband, your"
	cont "dad!"

	para "I... this is so"
	line "beautiful to feel"
	cont "unreal."

	para "I never thought"
	line "I'd ever see my"
	cont "old one and my"
	cont "kids again..."

	para "I owe you my life."
	line "Literally."
	done

_BluesHouseOakText::
	text "<PLAYER>!"

	para "You never cease to"
	line "amaze me!"

	para "You did the"
	line "impossible! My"
	cont "daughter and my"
	cont "son-in-law, you"
	cont "brought them back"
	cont "to me!"

	para "I feel like I am"
	line "reborn again."

	para "All the research"
	line "achievements..."

	para "The LEAGUE"
	line "championship..."

	para "They feel like"
	line "nothing in"
	cont "comparison to the"
	cont "happiness of"
	cont "being reunited"
	cont "with my family."

	para "Thank you. From"
	line "the bottom of my"
	cont "heart, thank you."
	done

; signs ---------------------

_BluesHouseSignText1::
	text "Two adults and"
	line "two kids."

	para "It looks like a"
	line "happy family, but"
	cont "for some reason"
	cont "it has a sad"
	cont "feeling on it."
;	xxxx "123456789012345678"
	done

_BluesHouseSignText2::
	text "There are two open"
	line "browser tabs."

	para "One is about how"
	line "to treat a"
	cont "certain medical"
	cont "condition."

	para "The other is an"
	line "article from"
	cont "years ago about"
	cont "three friends"
	cont "gone missing."
;	xxxx "123456789012345678"
	done

_BluesHouseSignText3::
	text "Is the pillow wet?"
;	xxxx "123456789012345678"
	done

_BluesHouseSignText4::
	text "It's a Switch."

	para "It's covered by a"
	line "thick layer of"
	cont "dust."
;	xxxx "123456789012345678"
	done

; new for RP ========================

_DaisyText_RP_Before::
	text "<PLAYER>...?!"
	line "What happened?!"

	para "You did WHAT?!"
	line "TEAM ROCKET?"
	cont "Are you nuts?!"
	cont "...it's a bad"
	cont "joke, isn't it?"

	para "...it's not."

	para "What will your"
	line "MOM think?"
	cont "She will be"
	cont "devastated."
	cont "And <RIVAL>..."
	cont "And Gramps..."

	para "We all had such"
	line "high expectations"
	cont "for you."
	cont "We respected you."

	para "We loved you."

	para "And you..."
	line "You became a"
	cont "filthy criminal."

	para "...leave."

	para "I don't want to see"
	line "you ever again."
;	xxxx "123456789012345678"
	done

_DaisyText_RP_After::
	text "<PLAYER>...?!"
	line "W-what..."
	
	para "What did you..."

	para "What did you"
	line "just say...?"

	para "No... It... You..."
	line "It's a joke, yes."
	cont "It's a horrib-"

	para "...No...?"

	para "AAAAAHHHHH!!!!!"
	line "WHY?!"
	cont "HOW COULD YOU"
	cont "KILL THEM?!"

	para "<RIVAL>!"
	line "Gramps!"

	para "YOU MONSTER!!!"
;	xxxx "123456789012345678"
	done

_BluesHouseScriptText1::
	text "AAAHHH!"

	para "No! No, no, WHY?!"

	para "...f-first my"
	line "parents..."
	cont "And now..."
	cont "<RIVAL>..."
	cont "and Gramps..."

	para "...I..."
	line "I can't continue."
	cont "This is too much."
	cont "This is too much."
	cont "I... can't..."
;	xxxx "123456789012345678"
	done

_BluesHouseTownMapText_RP::
	text "A map of KANTO!"
	line "Soon it will"
	cont "entirely belong"
	cont "to TEAM ROCKET,"
	cont "as well as every"
	cont "other region!"
;	xxxx "123456789012345678"
	done

_BluesHouseSignText1_RP::
	text "Two adults and"
	line "two kids."

	para "Family. Who needs"
	line "it, when one has"
	cont "the power of an"
	cont "organization?"
;	xxxx "123456789012345678"
	done

_BluesHouseSignText4_RP::
	text "It's a Switch"
	line "covered by a"
	cont "thick layer of"
	cont "dust, as it"
	cont "should be, given"
	cont "its uselessness."
;	xxxx "123456789012345678"
	done
