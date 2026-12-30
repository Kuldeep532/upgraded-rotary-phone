class_name StoryData
extends RefCounted
## Original forest discovery campaigns with accessible choices, action missions and guardian powers.
## Tension comes from mysteries, difficult choices, natural hazards and knowledge that helps a community.
##
## Scene format:
##   "id", "text", "c": [[choice text, next scene id or "END", decision rating 0-3], ...]
##   3 = safest response, 2 = balanced response, 1 = serious setback, 0 = critical failure.
##   optional: "tip" (real-life lesson), "calm" (optional breathing moment), "set" (world backdrop).
## Critical failures end the run; serious setbacks restart the campaign at Level 1.

const STORIES: Array = [
	{
		"id": "canopy_trail",
		"title": "Whispering Canopy Trail",
		"summary": "Walk the rainforest trail with Ranger Kavya and guide a school group safely.",
		"target_seconds": 10800.0,
		"setting": "jungle",
		"start": "a1",
		"fact": "Tall rainforest trees catch rain in their leaves, so the forest floor stays cool and damp.",
		"scenes": [
			{"id": "a1", "text": "Dawn lifts over the rainforest. {PLAYER}, the new junior ranger, meets Ranger Kavya at the trail station. She hands you a trail kit: a whistle, a map, a water bottle and a small first-aid pouch. Far to the west, a grey smudge of cloud hangs low and still. Locals call it the Grey Squall.", "female_line": "आज की यात्रा शुरू करने से पहले मौसम, नक्शा और सभी की तैयारी जाँच लेते हैं।", "male_line": "मैं समूह के साथ रहूँगा और रास्ते की स्थिति पर नज़र रखूँगा।",
				"c": [["Check the map and the weather board first", "a2", 3], ["Ask Kavya how each item helps", "a2", 2], ["Grab the kit and set off quickly", "a2", 1]],
				"tip": "Rangers check the map and the weather before every walk."},
			{"id": "a2", "text": "At the first fork, a trail marker lies face-down in the leaves. Blue arrows lead to the Waterfall Basin. Green arrows loop back to camp.", "female_line": "यह रास्ते का संकेत गलत दिशा दिखा सकता है। इसे ठीक करना ज़रूरी है।", "male_line": "मैं आसपास देखता हूँ कि कहीं कोई दूसरा संकेत भी तो नहीं गिरा।",
				"c": [["Stand the marker back where it belongs", "a3", 3], ["Note where it fell and tell Kavya later", "a3", 2], ["Leave it for someone else", "a3", 0]],
				"tip": "A fixed marker helps every walker who comes after you."},
			{"id": "a3", "text": "Three students and their teacher, Mr. Dev, stand at the fork looking unsure. A small girl named Tara asks whether the path is slippery.", "female_line": "तारा, घबराओ मत। हम सब साथ चलेंगे और फिसलन वाले हिस्से पर धीरे कदम रखेंगे।", "male_line": "बच्चों, अपने शिक्षक के पास रहो और रास्ते से बाहर मत जाना।",
				"c": [["Walk with them and share the map", "a4", 3], ["Ask them to wait while you scout ahead", "a3b", 2], ["Point to the blue arrows and walk on alone", "a4", 0]],
				"tip": "Staying together is the safest way to hike."},
			{"id": "a3b", "text": "You step a little way ahead, check the path, and come back quickly. It is muddy but clear. Everyone agrees it is better to walk together.", "female_line": "आगे कीचड़ है, लेकिन रास्ता साफ़ है। हम सब साथ चल सकते हैं।", "male_line": "मैंने आगे का रास्ता देख लिया है। कोई जल्दी करने की ज़रूरत नहीं।",
				"c": [["Set off together", "a4", 3]]},
			{"id": "a4", "text": "The trail climbs under giant buttress roots. Mud shines on the wooden steps. A long line of ants marches across the path.", "female_line": "लकड़ी की सीढ़ियाँ गीली हैं। एक-एक कदम सोचकर रखना।", "male_line": "सब लोग दूरी बनाए रखें और अपने कदमों को ध्यान से रखें।",
				"c": [["Step slowly, test each foothold, and step gently over the ants", "a5", 3], ["Let the group follow exactly in your steps", "a5", 3], ["Hurry up the steps", "a5", 0]],
				"tip": "Slow steps on wet wood keep everyone upright."},
			{"id": "a5", "text": "A hush falls. High above, hornbills call and leaves whisper. Tara murmurs, 'The forest is talking.' Nobody is in a hurry.", "female_line": "कुछ पल रुककर जंगल की आवाज़ें सुनते हैं। प्रकृति को समझने के लिए धैर्य चाहिए।", "male_line": "यह शांति हमें याद दिलाती है कि जंगल हमारा घर भी है।", "calm": true,
				"c": [["Take a calm breathing moment with the group", "a6", 3], ["Listen quietly for a few seconds, then walk on", "a6", 2]]},
			{"id": "a6", "text": "Mr. Dev's bottle is nearly empty. A clear stream bubbles across the path. Your kit has water purification tablets.", "female_line": "पानी बाँट लेते हैं, लेकिन झरने का पानी शुद्ध किए बिना कोई नहीं पिएगा।", "male_line": "मेरी बोतल में थोड़ा पानी बचा है। मैं बच्चों के साथ बाँट सकता हूँ।",
				"c": [["Share your bottle, and treat stream water before anyone drinks it", "a7", 3], ["Share a little water and plan a refill at camp", "a7", 2], ["Let the children drink straight from the stream", "a7", 0]],
				"tip": "Stream water should be treated before drinking."},
			{"id": "a7", "text": "A tiny bright frog sits on a leaf beside the path. Tara reaches out to touch it.", "female_line": "तारा, इस सुंदर मेंढक को दूर से देखो। इसे छूना सुरक्षित नहीं है।", "male_line": "जंगल के जीवों को उनके प्राकृतिक स्थान पर रहने देना चाहिए।",
				"c": [["Kindly explain that bright frogs are for watching, not touching", "a8", 3], ["Say 'one gentle finger only'", "a8", 1], ["Say nothing", "a8", 0]],
				"tip": "Many bright frogs have skin that can irritate. Look with your eyes, not your hands."},
			{"id": "a8", "text": "The first fat raindrops tap the canopy. The Grey Squall is drifting closer. Everyone looks at you.", "female_line": "बारिश तेज़ होने से पहले हमें सुरक्षित शरणस्थल पहुँचना होगा।", "male_line": "मैं पीछे चल रहे सभी लोगों को साथ लेकर आ रहा हूँ।", "set": "storm",
				"c": [["Head for the ranger shelter on the green loop", "a9", 3], ["Wait under a very tall lone tree", "a9", 0], ["Keep going to the waterfall anyway", "a9", 1]],
				"tip": "Move to shelter early. A tall lone tree is poor cover."},
			{"id": "a9", "text": "On the green loop, a heavy branch has fallen across the path. It is far too big to lift alone.", "female_line": "सब लोग यहीं रुकें। मैं सीटी से Kavya को मदद के लिए बुलाती हूँ।", "male_line": "मैं रास्ता खाली होने तक समूह को सुरक्षित दूरी पर रखूँगा।",
				"c": [["Ask the group to wait, and blow two short whistle calls for Kavya", "a10", 3], ["Ask the group to help you lift it carefully together", "a10", 2], ["Squeeze underneath it", "a10", 0]],
				"tip": "Call for help with the whistle. Never squeeze under heavy branches."},
			{"id": "a10", "text": "Kavya and a helper arrive and move the branch. Everyone reaches the shelter just as the rain drums down. Tara hands you a leaf shaped like a heart. 'For our trail helper.'", "female_line": "सब सुरक्षित पहुँच गए। अब रास्ते के गिरे संकेत और टूटी शाखा की जानकारी दर्ज करते हैं।", "male_line": "आज सबने मिलकर अच्छा काम किया। मैं घटना का विवरण लॉग में लिख देता हूँ।",
				"c": [["Sign the trail log: note the fallen marker and the branch", "a11", 3], ["Sit down and share tea", "a11", 2]]},
		],
	},
	{
		"id": "waterfall_basin",
		"title": "Waterfall Basin Watch",
		"summary": "Look after the waterfall viewing deck and keep visitors safe as the water rises.",
		"target_seconds": 10800.0,
		"setting": "waterfall",
		"start": "b1",
		"fact": "Water below a waterfall can swirl and pull strongly, so it is never safe for swimming.",
		"scenes": [
			{"id": "b1", "text": "The waterfall thunders into a green basin. You wear a bright volunteer vest at the viewing deck. Visitors are arriving. Kavya asks you to begin with the safety signs and railings.", "female_line": "पहले रेलिंग, चेतावनी संकेत और देखने वाले मंच की जाँच करते हैं।", "male_line": "मैं आगंतुकों को तब तक सुरक्षित दूरी पर रखता हूँ।",
				"c": [["Check that signs and railings are clear and steady", "b2", 3], ["Greet visitors straight away", "b2", 2], ["Take photos of the view", "b2", 0]],
				"tip": "Safety checks come first, before welcoming crowds."},
			{"id": "b2", "text": "A mist-slick rock ledge near the pool shows scuff marks. The sign there is half hidden by ferns.", "female_line": "यह चट्टान बहुत फिसलन भरी है। यहाँ स्पष्ट चेतावनी और अवरोध लगाना होगा।", "male_line": "मैं चेतावनी को ऐसी जगह रखूँगा जहाँ सब आसानी से देख सकें।",
				"c": [["Place a cone and a clear sign at the ledge", "b3", 3], ["Kindly tell visitors why the ledge is slippery", "b3", 2], ["Ignore it", "b3", 0]],
				"tip": "A clear barrier plus a kind explanation keeps people safe."},
			{"id": "b3", "text": "Mr. Rao wants to climb the wet rocks for a better photo. His grandson Veer cheers him on.", "female_line": "श्री राव, तस्वीर मंच से भी अच्छी आएगी। कृपया गीली चट्टानों पर मत चढ़िए।", "male_line": "दादाजी, हम यहीं से झरने की तस्वीर ले सकते हैं।",
				"c": [["Offer a better photo angle from the deck rail", "b4", 3], ["Point to the sign and politely ask him to stay on the deck", "b4", 2], ["Say it is his choice", "b4", 0]],
				"tip": "Offer a safe alternative. People usually accept one."},
			{"id": "b4", "text": "Mist cools your face. The water has been falling here for thousands of years, steady and unhurried. Take a moment.", "female_line": "कुछ पल शांत होकर पानी की आवाज़ सुनते हैं।", "male_line": "यहाँ की शांति अच्छी है, लेकिन हमें सुरक्षा पर ध्यान बनाए रखना है।", "calm": true,
				"c": [["Take a calm breathing moment", "b5", 3], ["Carry on with the day", "b5", 2]]},
			{"id": "b5", "text": "Upstream, floating leaves have blocked the small side channel that carries extra water away. Water is spilling onto the deck path.", "female_line": "पानी मंच की ओर आ रहा है। सूखी ज़मीन पर रहकर औज़ार से पत्तियाँ हटाते हैं।", "male_line": "मैं रास्ते पर चेतावनी लगाकर बाकी लोगों को दूसरी ओर भेजता हूँ।",
				"c": [["Use the long rake from the deck to clear the leaves, staying on dry ground", "b6", 3], ["Put a wet-path sign up and call Kavya", "b6", 2], ["Wade in to pull the leaves out by hand", "b6", 0]],
				"tip": "Use tools from safe ground. Never wade into moving water."},
			{"id": "b6", "text": "A hiker named Leela rushes over. Her friend's hat blew into the pool, and she wants to dive in for it.", "female_line": "लीला, पानी में उतरना खतरनाक है। हम किनारे से लंबे डंडे की मदद लेंगे।", "male_line": "टोपी के लिए अपनी जान जोखिम में मत डालिए। मैं मदद करता हूँ।",
				"c": [["Calmly explain the pool is dangerous, and hook the hat with the long pole from the bank", "b7", 3], ["Say it is only a hat, and walk her back to the deck", "b7", 2], ["Let her dive", "b7", 0]],
				"tip": "Currents below waterfalls are strong. Reach from the bank instead."},
			{"id": "b7", "text": "A deep rumble rolls from upstream. Kavya's radio crackles: heavy rain up the mountain means the falls may rise fast within the hour.", "female_line": "ऊपर पहाड़ों पर भारी बारिश हुई है। सभी आगंतुकों को अभी ऊँचे मंच पर ले चलते हैं।", "male_line": "मैं समूह को सूचना देता हूँ और किसी को भी नीचे नहीं जाने दूँगा।", "set": "storm",
				"c": [["Give visitors a friendly early notice and walk them to the high platform", "b8", 3], ["Wait and watch the water", "b8", 1], ["Say nothing so nobody worries", "b8", 0]],
				"tip": "When water may rise, move people early."},
			{"id": "b8", "text": "On the high platform, Veer counts the stripes of falling water. He is nervous. Mr. Rao tells jokes to help.", "female_line": "वीर, चलो पानी की धारियों को गिनते हैं। हम सुरक्षित ऊँचाई पर हैं।", "male_line": "मैं सबको साथ रखूँगा। पानी कम होने तक यहीं इंतज़ार करेंगे।", "set": "waterfall",
				"c": [["Show Veer the platform is far above any rise, and count stripes together", "b9", 3], ["Tell him not to worry", "b9", 1], ["Play a game of spotting waterfall colors", "b9", 2]]},
			{"id": "b9", "text": "The falls swell loud and brown, but the platform stays dry. Then the crest passes and the water begins to ease. Kavya radios: 'All clear soon.'", "female_line": "पानी कम होता दिख रहा है, लेकिन आधिकारिक अनुमति मिलने तक कोई नीचे नहीं जाएगा।", "male_line": "मैं रेडियो पर अंतिम सूचना की पुष्टि कर रहा हूँ।",
				"c": [["Wait for Kavya's all clear before anyone goes down", "b10", 3], ["Ask everyone to stay a little longer, just to be sure", "b10", 2], ["Lead the group down right now", "b10", 0]],
				"tip": "Wait for the all clear. Water can stay high after the peak."},
			{"id": "b10", "text": "The all clear comes. A rainbow arcs across the mist. Visitors cheer. Leela gives you the rescued hat to wear for the rest of the day.", "female_line": "अब अनुमति मिल गई है। पहले जलस्तर और सुरक्षा संकेतों का रिकॉर्ड पूरा करते हैं।", "male_line": "मैं मंच की जाँच करूँगा और अगली बार के लिए जलस्तर की जानकारी दर्ज करूँगा।", "set": "dawn",
				"c": [["Log the water level, clean the deck signs, and note the rise for next time", "b11", 3], ["Enjoy the rainbow", "b11", 2]]},
		],
	},
	{
		"id": "river_crossing",
		"title": "River Crossing Day",
		"summary": "Help a family cross a wide river using a safe route, a rope line and a calm plan.",
		"target_seconds": 10800.0,
		"setting": "river",
		"start": "c1",
		"fact": "A good field record includes a measurement, date, location and method. Estimates should be labelled as estimates.",
		"scenes": [
			{"id": "c1", "text": "A wide brown river separates the village from the clinic path. A family needs to cross for a health camp: Grandmother Sita, her daughter Sanya, and two children. Kavya gives you a rope bag and a depth stick.", "female_line": "नदी पार करने से पहले हमें दोनों किनारों और पानी के बहाव को ध्यान से देखना होगा।", "male_line": "मैं परिवार के साथ रहूँगा और सुरक्षित रास्ते की जाँच में मदद करूँगा।",
				"c": [["Look upstream and downstream for the safest crossing spot", "c2", 3], ["Ask a villager who knows the river", "c2", 2], ["Pick the narrowest-looking spot", "c2", 1]],
				"tip": "Narrow can mean deep and fast. Look at the whole river first."},
			{"id": "c2", "text": "Upstream: a wide gravel bar, calm and shallow-looking. Midstream: a smooth dark patch. Downstream: a bend with loud white water.", "female_line": "चौड़ा उथला हिस्सा बेहतर लग रहा है, लेकिन गहराई नापे बिना निर्णय नहीं लेंगे।", "male_line": "मैं किनारे से गहराई की जाँच करता हूँ। तेज़ बहाव को भी ध्यान में रखना होगा।",
				"c": [["Test the gravel bar with the depth stick from the bank", "c3", 3], ["Use the smooth dark patch, it looks calm", "c3", 0], ["Try the loud bend", "c3", 0]],
				"tip": "Smooth dark water is often deep. Wide gravel bars are usually shallow."},
			{"id": "c3", "text": "Your stick shows knee-deep water, but the current is brisk. Grandmother Sita smiles nervously.", "female_line": "पानी घुटने तक है, फिर भी बहाव तेज़ है। सुरक्षा रस्सी के बिना आगे नहीं बढ़ेंगे।", "male_line": "मैं रस्सी बाँधने के लिए मज़बूत जगह देखता हूँ।",
				"c": [["Plan a safety rope across the shallowest line", "c4", 3], ["Look for a footbridge upstream", "c3b", 2], ["Cross without a rope, it is only knee deep", "c4", 0]],
				"tip": "Even knee-deep water can push hard. A rope line adds a lot of safety."},
			{"id": "c3b", "text": "A narrow bamboo footbridge hangs a short walk upstream. Several planks are loose and one is cracked.", "female_line": "यह बाँस का पुल टूटा हुआ है। इसे असुरक्षित बताकर हम नदी वाले सुरक्षित विकल्प पर लौटेंगे।", "male_line": "मैं पुल पर किसी को जाने नहीं दूँगा और मरम्मत के लिए इसकी सूचना दूँगा।",
				"c": [["Mark the bridge as unsafe, and return to the gravel bar plan", "c4", 3], ["Walk the loose bridge anyway", "c4", 0]],
				"tip": "A bridge with loose planks is not safe. Report it instead."},
			{"id": "c4", "text": "A village helper, Naveen, ties the rope to a sturdy tree on each bank. It hangs waist-high and taut. A pack of life jackets sits beside you.", "female_line": "सबके लाइफ जैकेट पहनने और पट्टियाँ ठीक से कसने के बाद ही आगे बढ़ेंगे।", "male_line": "मैं हर व्यक्ति की जैकेट और रस्सी की गाँठ दोबारा जाँचता हूँ।",
				"c": [["Put life jackets on everyone and check the straps", "c5", 3], ["Life jackets only for the children", "c5", 2], ["Skip them, the water is low", "c5", 0]],
				"tip": "Life jackets are for everyone in moving water."},
			{"id": "c5", "text": "Before crossing, take one slow breath. The water is cold and loud. A calm start makes steady steps.", "female_line": "डर लगना स्वाभाविक है। हम जल्दबाज़ी नहीं करेंगे और एक-एक कदम चलेंगे।", "male_line": "मैं आपके साथ हूँ, सीता जी। हम सब सुरक्षित योजना का पालन करेंगे।", "calm": true,
				"c": [["Take a calm breathing moment", "c6", 3], ["Go straight in", "c6", 1]]},
			{"id": "c6", "text": "You explain the plan: face upstream, side-step, keep two hands or one hand and one foot always steady, and loosen backpack hip belts.", "female_line": "धारा की ओर देखकर धीरे-धीरे बगल में कदम रखना है। कमर की ढीली पट्टियाँ भी खोल दें।", "male_line": "मैं बच्चों को नियम समझा दूँगा और रस्सी के पास रहूँगा।",
				"c": [["Teach the steady rule and loosen hip belts", "c7", 3], ["Hold hands in a chain without using the rope", "c7", 1], ["Say 'go as fast as you can'", "c7", 0]],
				"tip": "Slow and steady beats fast in moving water."},
			{"id": "c7", "text": "Halfway across, a log drifts slowly toward the rope line.", "female_line": "सब रुक जाएँ। लकड़ी को बह जाने दें, फिर आगे बढ़ेंगे।", "male_line": "मैं रस्सी पर नज़र रखता हूँ। कोई भी बहती लकड़ी को पैर से नहीं धकेलेगा।",
				"c": [["Call everyone to pause and let the log pass", "c8", 3], ["Hurry on to beat the log", "c8", 1], ["Push the log away with your foot", "c8", 0]],
				"tip": "Pause and let debris float by. Do not push it."},
			{"id": "c8", "text": "The children reach the far bank, laughing. Grandmother Sita is slower but steady, leaning on the rope.", "female_line": "सीता जी, हम आपकी गति से चलेंगे। आपको जल्दी करने की ज़रूरत नहीं है।", "male_line": "मैं दूसरी ओर से रास्ता खाली रखूँगा। आप आराम से आइए।",
				"c": [["Walk beside her, matching her pace", "c9", 3], ["Wait on the far bank", "c9", 1], ["Call out for her to hurry", "c9", 0]],
				"tip": "Match the slowest walker's pace."},
			{"id": "c9", "text": "Everyone crosses safely. There are dry socks, warm tea, and a clinic camp waiting. Kavya asks you to write down what you learned for the river log.", "female_line": "सब सुरक्षित पहुँच गए। अब पानी की गहराई, रास्ते और टूटे पुल का रिकॉर्ड लिखते हैं।", "male_line": "मैं परिवार को स्वास्थ्य शिविर तक पहुँचाने में मदद करता हूँ।",
				"c": [["Record the water level, the safe gravel line and the loose bridge", "c10", 3], ["Say it was easy", "c10", 1]]},
			{"id": "c10", "text": "A heron steps through the shallows, calm as a statue. Kavya opens the river observation notebook. Three records disagree: yesterday's water mark, today's depth-stick reading and a resident's memory. She asks you to decide what counts as reliable evidence. The river is not a puzzle to conquer; it is a living system to understand.", "female_line": "तीनों रिकॉर्ड अलग-अलग समय और तरीकों से बने हैं। हमें उन्हें अलग पहचानकर दर्ज करना चाहिए।", "male_line": "मैं माप का समय, स्थान और तरीका लिखता हूँ, ताकि तुलना सही हो।", "set": "dawn",
				"c": [["Record the date, location and measured depth, and label the memory as an estimate", "c11", 3], ["Choose the most confident-sounding account", "c11", 0], ["Average all three without checking how they were collected", "c11", 1]],
				"tip": "Separate direct measurements from estimates, and always record when and where evidence was collected."},
			{"id": "c11", "text": "The team compares the notes and discovers that the old water mark was measured after rainfall upstream, while today's reading was taken before the current settled. The apparent contradiction has a reason. Kavya asks you to teach the children how to check a claim.", "female_line": "किसी दावे पर भरोसा करने से पहले पूछें कि माप कब और कैसे लिया गया था।", "male_line": "पुराने और नए आँकड़ों का अंतर समझने के लिए स्रोत और समय जाँचना होगा।",
				"c": [["Ask what was measured, when it was measured and whether the method was consistent", "c12", 3], ["Tell them the newest number must always be correct", "c12", 1], ["Ignore the difference", "c12", 0]],
				"tip": "Good investigators check the source, timing and method before drawing a conclusion."},
			{"id": "c12", "text": "The notebook now contains a clear record, a safe crossing map and a note that the damaged footbridge needs trained repair. The family reaches the health camp by the approved route. Kavya says, 'Knowledge is useful when it is careful, shared and honest.'", "female_line": "सही जानकारी तभी उपयोगी है जब हम उसे ईमानदारी से साझा करें और सुरक्षित रास्ता अपनाएँ।", "male_line": "मैं नदी का सत्यापित मार्गदर्शक गाँव के साथ साझा करूँगा।",
				"c": [["Share the verified river guide with the village and save the observations for future comparison", "c13", 3], ["Keep the notes in your own bag", "c13", 1]]},
		],
	},
	{
		"id": "storm_shelter",
		"title": "Thunderstorm Shelter",
		"summary": "The Grey Squall arrives. Lead a camp party to shelter, calmly and in good order.",
		"target_seconds": 10800.0,
		"setting": "storm",
		"start": "d1",
		"fact": "Count seconds from lightning flash to thunder. If it is under thirty, go indoors and wait thirty minutes after the last thunder.",
		"scenes": [
			{"id": "d1", "text": "A distant thunderclap. The Grey Squall has finally arrived: a dark wall of cloud sliding over the hills. You are at Open Meadow Camp with a party of eight.", "female_line": "बादल बहुत तेज़ी से आ रहे हैं। पहले बिजली और गर्जना के बीच का समय जाँचते हैं।", "male_line": "मैं सभी आठ लोगों को इकट्ठा रखता हूँ और सुरक्षित रास्ते की तैयारी करता हूँ।",
				"c": [["Count the seconds between flash and thunder to judge the distance", "d2", 3], ["Pack up the picnic first", "d2", 1], ["Keep playing games", "d2", 0]],
				"tip": "Count flash to thunder. Under thirty seconds means seek shelter now."},
			{"id": "d2", "text": "A flash. You count: one, two, three... the thunder cracks at twelve. It is close.", "female_line": "गर्जना बारह सेकंड में सुनाई दी। तूफ़ान पास है। सभी लोग अभी शरणस्थल की ओर चलें।", "male_line": "मैं पीछे रह गए लोगों को साथ लेकर आ रहा हूँ।",
				"c": [["Move everyone toward the ranger hut now", "d3", 3], ["Wait and see if it passes", "d3", 0], ["Gather under the big lone tree", "d3", 0]],
				"tip": "Under thirty seconds, go inside. Lone tall trees draw lightning."},
			{"id": "d3", "text": "The hut can be reached across the open ridge, or by the forest trail along the low stream bank.", "female_line": "खुले मैदान से नहीं जाएँगे। पेड़ों के बीच वाले सुरक्षित रास्ते पर दूरी बनाकर चलें।", "male_line": "मैं समूह के आगे रहूँगा और सबको रास्ते पर बनाए रखूँगा।",
				"c": [["Take the low wooded trail and keep a few steps apart", "d4", 3], ["Take the wooded trail, all bunched together", "d4", 2], ["Cross the open ridge, it is quicker", "d4", 0]],
				"tip": "Avoid open ridges. A few steps of spacing is safer."},
			{"id": "d4", "text": "On the forest path, a toddler named Mini is carried by her dad. She cries at the thunder.", "female_line": "मिनी, उस रोशनी को देखो। हम उसी सुरक्षित झोपड़ी तक धीरे-धीरे पहुँचेंगे।", "male_line": "मैं मिनी को संभाले हुए हूँ। आप सबके साथ चलते रहिए।",
				"c": [["Speak softly, point to the hut lantern, and walk steadily", "d5", 3], ["Hum a calm song together while you walk", "d5", 3], ["Tell her not to cry", "d5", 1]],
				"tip": "A soft voice and a clear goal calm a frightened child."},
			{"id": "d5", "text": "A bright flash close by. The group startles. You count four seconds.", "female_line": "बिजली पास है, लेकिन शरणस्थल बहुत दूर नहीं। शांत रहकर आगे बढ़ते हैं।", "male_line": "सब लोग एक-दूसरे से थोड़ा फासला रखें और चलते रहें।",
				"c": [["Keep moving calmly to the hut, a few steps apart", "d6", 3], ["Sit down on the damp ground right here", "d6", 1], ["Stop under the nearest tall tree", "d6", 0]],
				"tip": "Shelter is close. Keep going calmly."},
			{"id": "d6", "text": "The hut door creaks open. Inside: benches, a lantern and a kettle. Rain hammers the roof.", "female_line": "अंदर आने के बाद सबकी गिनती दो बार करेंगे। कोई भी पीछे नहीं छूटना चाहिए।", "male_line": "मैं दरवाज़े के पास खड़ा होकर सबके आने की पुष्टि करता हूँ।", "set": "hut",
				"c": [["Count heads, and count again before shutting the door", "d7", 3], ["Let everyone settle first", "d7", 1]],
				"tip": "Always count heads when you reach shelter."},
			{"id": "d7", "text": "Mr. Nair holds a metal umbrella and wants to stand at the open window to watch the lightning.", "female_line": "श्री नायर, कृपया खिड़की से दूर बैठिए। तूफ़ान में धातु और पानी के नल से भी दूरी रखें।", "male_line": "मैं छाता दरवाज़े के पास रख देता हूँ और आपके लिए सीट लाता हूँ।",
				"c": [["Invite him to sit away from windows, metal and the water tap", "d8", 3], ["Ask him to leave the umbrella by the door", "d8", 1], ["Let him watch from the window", "d8", 0]],
				"tip": "In a storm, stay away from windows, metal and plumbing."},
			{"id": "d8", "text": "Rain drums the roof. Mini falls asleep on her dad's shoulder. The lantern glows. For a moment everything is simple and safe.", "female_line": "हम सब सुरक्षित हैं। अब शांत होकर आख़िरी गर्जना के बाद का समय पूरा होने देते हैं।", "male_line": "मैं सबकी सुविधा देखता हूँ। बाहर जाने की जल्दी नहीं करेंगे।", "calm": true,
				"c": [["Take a calm breathing moment", "d9", 3], ["Quietly check everyone is comfortable", "d9", 2]]},
			{"id": "d9", "text": "The thunder grows fainter. The gaps lengthen: twenty seconds, thirty, forty.", "female_line": "आख़िरी गर्जना के बाद पूरे तीस मिनट इंतज़ार करना ज़रूरी है।", "male_line": "मैं समय देखता रहूँगा और अनुमति से पहले किसी को बाहर नहीं जाने दूँगा।",
				"c": [["Wait the full thirty minutes after the last thunder", "d10", 3], ["Peek out every few minutes", "d10", 1], ["Leave as soon as the rain softens", "d10", 0]],
				"tip": "Wait thirty minutes after the last thunder."},
			{"id": "d10", "text": "Sun threads through the clouds. The meadow gleams. A double rainbow stands over the river.", "female_line": "बारिश थम गई है, लेकिन बाहर निकलने से पहले रास्ते और गिरी शाखाओं की जाँच करेंगे।", "male_line": "मैं समूह को साथ लेकर सुरक्षित रास्ते से बाहर चलूँगा।", "set": "dawn",
				"c": [["Check for puddles, fallen branches and slippery ground, then walk out together", "d11", 3], ["Run ahead onto the meadow", "d11", 1]],
				"tip": "Check the path after a storm. Walk together."},
		],
	},
	{
		"id": "dawn_renewal",
		"title": "Dawn After the Storm",
		"summary": "Help the forest heal: mark hazards, plant native saplings and clear the stream.",
		"target_seconds": 10800.0,
		"setting": "dawn",
		"start": "e1",
		"fact": "Native plants support local insects, birds and soil, so they help a forest recover faster.",
		"scenes": [
			{"id": "e1", "text": "Morning after the storm. The forest drips with light. Kavya hands out gloves and a tray of saplings. 'Let's help the forest heal.'", "female_line": "आज हम जंगल को फिर से सँवारेंगे। सबसे पहले रास्ते के छिपे ख़तरों की जाँच करें।", "male_line": "मैं स्वयंसेवकों को दस्ताने देता हूँ और काम के क्षेत्र बाँटता हूँ।",
				"c": [["Survey the trail for hazards and mark them first", "e2", 3], ["Start planting right away", "e2", 1], ["Wait for others to decide", "e2", 1]],
				"tip": "Survey first. Hazards can hide after a storm."},
			{"id": "e2", "text": "A slumped, muddy riverbank has cracked near the main path.", "female_line": "यह नदी किनारा धँस रहा है। इसे बंद करके सबको ऊपरी रास्ते से ले चलें।", "male_line": "मैं चेतावनी की पट्टी लगाता हूँ ताकि कोई भी इस किनारे पर न जाए।",
				"c": [["Put up tape and a sign, and use the upper path", "e3", 3], ["Tell volunteers to step carefully", "e3", 1], ["Walk across it to test it", "e3", 0]],
				"tip": "Never test a slumped bank by standing on it."},
			{"id": "e3", "text": "Under a fallen branch, a small bird's nest rests in the grass with three speckled eggs. No bird is in sight.", "female_line": "घोंसले और अंडों को हाथ नहीं लगाना है। हम दूर से निगरानी करेंगे और विशेषज्ञ को बताएँगे।", "male_line": "मैं लोगों को घोंसले से दूर रखता हूँ। पक्षियों को सुरक्षित रहने दें।",
				"c": [["Leave the nest, watch from a distance, and tell Kavya", "e4", 3], ["Put it back in the tree yourself", "e4", 1], ["Take the eggs home to keep them warm", "e4", 0]],
				"tip": "Wild animals are best helped by experts. Keep your distance."},
			{"id": "e4", "text": "The sapling tray holds neem, banyan, jamun, and one pretty plant from far away.", "female_line": "स्थानीय मिट्टी और मौसम के अनुकूल देशी पौधे ही चुनेंगे।", "male_line": "मैं पौधों की सूची जाँचता हूँ ताकि बाहर की प्रजाति न लग जाए।",
				"c": [["Choose native saplings that suit this soil and damp spot", "e5", 3], ["Plant the pretty far-away one", "e5", 1], ["Plant anything anywhere", "e5", 0]],
				"tip": "Native plants fit the land and help local wildlife."},
			{"id": "e5", "text": "A pause between jobs. Sunlight pours through the canopy, and steam rises from the leaves. Birdsong returns.", "female_line": "थोड़ी देर रुककर प्रकृति की आवाज़ सुनते हैं। फिर काम शुरू करेंगे।", "male_line": "पक्षियों की आवाज़ लौट रही है। जंगल धीरे-धीरे सँभल रहा है।", "calm": true,
				"c": [["Take a calm breathing moment", "e6", 3], ["Keep working", "e6", 2]]},
			{"id": "e6", "text": "Kavya shows you how to plant a sapling.", "female_line": "पौधे की जड़ों के लिए चौड़ा गड्ढा खोदें और तने को मिट्टी में बहुत गहरा न दबाएँ।", "male_line": "मैं पौधे को सीधा पकड़ता हूँ। आप मिट्टी हल्के हाथ से भर दीजिए।",
				"c": [["Dig a hole twice as wide as the roots, set the sapling, press and water gently", "e7", 3], ["Push it into a shallow hole", "e7", 1], ["Bury the stem deep", "e7", 0]],
				"tip": "Wide, not deep. The stem should stay above the soil."},
			{"id": "e7", "text": "Litter has washed down the stream: bottles and wrappers pile up on the bank.", "female_line": "कचरा किनारे से औज़ार की मदद से उठाएँ। तेज़ बहते पानी में हाथ नहीं डालना है।", "male_line": "मैं सूखे किनारे पर कचरे को अलग-अलग जमा करता हूँ।",
				"c": [["Wear gloves, use a grabber from the bank, and sort recyclables", "e8", 3], ["Collect only what you can see on dry ground", "e8", 2], ["Reach into the fast water", "e8", 0]],
				"tip": "Work from the bank with tools, not in fast water."},
			{"id": "e8", "text": "Young volunteers arrive. A little boy named Arun has a blister from his new shoes.", "female_line": "अरुण, पहले आराम करो। मैं तुम्हें पट्टी, पानी और छाया देता हूँ।", "male_line": "मैं Kavya को बता देता हूँ ताकि वह तुम्हारे जूते और छाले की जाँच कर सके।",
				"c": [["Offer a plaster, shade, water and a short rest", "e9", 3], ["Ask Kavya to check it", "e9", 2], ["Tell him to ignore it", "e9", 0]],
				"tip": "Care for small hurts early, and rest."},
			{"id": "e9", "text": "By noon, twenty saplings stand in the ground, the stream runs clear and the trail is marked. Friends from all your journeys gather: Tara, Veer, Mr. Rao, Sita and the camp party.", "female_line": "आज सबने मिलकर बहुत अच्छा काम किया। अब हम सबकी मेहनत और सीख को दर्ज करेंगे।", "male_line": "मैं सभी स्वयंसेवकों के नाम और लगाए गए पौधों की संख्या लिखता हूँ।",
				"c": [["Thank everyone and write the Guardian pledge together", "e10", 3], ["Rest alone for a bit", "e10", 2]]},
			{"id": "e10", "text": "Kavya hands you a small green badge: Forest Guardian. 'The Grey Squall will come again, as storms always do. Next time, we will be ready.' A hornbill calls from the canopy.", "female_line": "यह बैज सिर्फ़ सम्मान नहीं, जंगल की देखभाल का वादा है।", "male_line": "मैं भी इस वादे को निभाऊँगा और अगली पीढ़ी को इसकी सीख दूँगा।",
				"c": [["Add your name to the Guardians' log", "e11", 3], ["Say your goodbyes", "e11", 2]]},
		],
		},

	{
		"id": "guardians_promise",
		"title": "The Guardians' Promise: The Unanswered Signal",
		"summary": "The team solves the rain-gauge mystery, but a hidden mark, an impossible signal and a message from an unknown ranger reveal that the Grey Squall was only the beginning.",
		"target_seconds": 10800.0,
		"setting": "dawn",
		"start": "f1",
		"fact": "Reliable observations need a working instrument, a consistent method, a time and place, and comparison with trusted sources.",
		"scenes": [
			{"id": "f1", "text": "Weeks have passed since the Grey Squall. At sunset, {PLAYER} returns to the ranger station with Kavya. The five journey logs are spread across the table. As the team compares them, Kavya notices a tiny symbol drawn in the same corner of every log: a circle crossed by three short lines. None of the rangers remembers drawing it. The ink looks old, but the mark was not there when the logs were first written.", "set": "dawn",
				"female_line": "Kavya says, These marks are on all five logs. I checked them before. They were not there then.",
				"male_line": "A male ranger says, Someone may have copied the symbol, but we need evidence before deciding what it means.",
				"c": [["Compare the marks carefully and record where each one appears", "f2", 3], ["Ask the team if anyone recognises the symbol", "f2", 2]]},
			{"id": "f2", "text": "The team opens the rain-gauge notebook. The gauge recorded heavy rain on a clear afternoon, then almost nothing during a storm. A leaf and mud partly blocked its funnel, and its stand was bent. Beneath the muddy ring on the last page, however, you find the same three-line symbol, followed by a set of faint numbers. Kavya asks you to preserve the page and investigate without guessing.",
				"female_line": "Kavya says, The blocked funnel explains the wrong readings. It does not explain who left this mark or these numbers.",
				"male_line": "The male ranger says, Photograph the page and write down the numbers exactly. Do not erase or alter anything.",
				"c": [["Photograph the page, record the numbers and preserve the original notebook", "f3", 3], ["Straighten the gauge and trust its next reading", "f3", 0], ["Assume the marks are a prank and discard the page", "f3", 0]],
				"tip": "Preserve evidence first. A practical explanation for one clue does not explain every clue."},
			{"id": "f3", "text": "A trained ranger clears the funnel and levels the gauge. The team compares its readings with a nearby official weather station. The instrument now works correctly. When the faint numbers are plotted on the station map, they point to a place beyond the six familiar trails: an old observation post labelled Northwatch. The post was closed years ago, and no one on the team knows why.",
				"female_line": "Kavya says, The rain-gauge problem is solved. But these coordinates lead somewhere that is missing from our current maps.",
				"male_line": "The male ranger says, Northwatch was removed from the active route list. I have never seen it marked in this notebook.",
				"c": [["Verify the coordinates against the archived map and contact the ranger station", "f4", 3], ["Head towards Northwatch immediately", "f4", 0], ["Change the map to make the numbers fit a familiar trail", "f4", 0]],
				"tip": "Check unusual information against reliable records and do not travel to an unverified location."},
			{"id": "f4", "text": "The archive map confirms that Northwatch once monitored weather beyond the ridge. Its records stop abruptly on the same date that the first Grey Squall warning was entered. While the team studies the map, Tara notices a second detail: six small marks form a path from the ranger station towards Northwatch. Five match the symbols in the journey logs. The sixth is drawn beside a blank space where a name should be.",
				"female_line": "Kavya says, Five marks match our five journeys. What happened at the sixth point?",
				"male_line": "The male ranger says, The archive has a missing page. Someone has carefully removed only the page with the station keeper's name.",
				"c": [["Record the missing page and ask the archive team to check the original register", "f5", 3], ["Guess who the missing keeper was", "f5", 0], ["Take the old map out of the archive without permission", "f5", 0]],
				"tip": "A missing record is a clue, not proof. Keep the original evidence safe."},
			{"id": "f5", "text": "The team completes the safety plan and reports the Northwatch discovery to the regional ranger office. The radio is switched off for the night, but just as the sun disappears, it clicks on by itself. Static fills the room. Then a calm voice speaks through the radio. The signal is weak, and the voice gives no name. It says that the six marks have appeared again, and that the team must not open the old station alone. Before anyone can reply, the signal cuts out.", "calm": true,
				"female_line": "Kavya whispers, That radio was switched off. Who knew about the six marks?",
				"male_line": "The male ranger says, I heard a voice, but I could not identify it. We must report this signal and wait for the regional team.",
				"c": [["Write down the exact message, time and radio details, then report it", "f6", 3], ["Turn the radio back on and answer the unknown caller", "f6", 1]]},
			{"id": "f6", "text": "The team records the signal and secures the notebook. Kavya places the Forest Guardian badge beside the new community badge. Just then, the radio crackles one final time. The unknown voice returns, clearer than before: 'If you are listening, the first six marks have been found. Do not follow the seventh until the bell rings at Northwatch. And Kavya... ask her what happened on the night the station went silent.' Kavya goes completely still. The male ranger looks at her, waiting for an answer. She slowly turns the old map over. On its back, written in fresh ink, are the words: 'SHE KNOWS.' The screen fades before Kavya can speak. The mystery is not solved. The next journey has only just begun.", "set": "dawn",
				"female_line": "Kavya says, I... I thought that station had been forgotten. How does that voice know my name?",
				"male_line": "The male ranger says, The signal is gone. Kavya, what happened at Northwatch? Who was there with you?",
				"c": [["Save the evidence, report the message and wait for the authorised investigation", "f7", 3], ["Close the notebook and promise to return when the next signal comes", "f7", 2]]}
		],
	},
	{
		"id": "northwatch_bell",
		"title": "Chapter Seven: The Northwatch Bell",
		"summary": "Return to Northwatch with the ranger team, uncover the missing station record and learn why the bell went silent.",
		"target_seconds": 10800.0,
		"setting": "jungle",
		"start": "g1",
		"fact": "Reliable investigations preserve original evidence, verify sources and keep people safe.",
		"scenes": [
			{"id":"g1","text":"The morning after the Northwatch radio message, the regional ranger office sends a trained team to the old station. Kavya is quiet as the group checks the verified route, radio contact and visitor register.","female_line":"कव्या कहती हैं: We will follow the verified route, stay together and record every observation accurately.","male_line":"मैं कहता हूँ: I will check the team list, radio contact and agreed meeting point.","set":"dawn","c":[["Complete the safety briefing and confirm the route with the team","g2",3],["Ask the lead ranger to repeat the route and meeting point","g2",2]]},
			{"id":"g2","text":"Northwatch stands beyond a quiet woodland ridge. The station door is closed, and a faded notice asks visitors to wait for an authorised ranger.","female_line":"कव्या कहती हैं: We must not force the door or disturb the station. Let the authorised lead inspect it.","male_line":"मैं कहता हूँ: I will photograph the notice from the marked path and note the time.","set":"autumn_forest","c":[["Wait for the authorised lead and record the station exterior from the path","g3",3],["Ask the station office to confirm who holds the key","g3",2],["Try the door and enter alone","g3",0]]},
			{"id":"g3","text":"The lead ranger arrives with the station keeper, Meera. She recognises the bell symbol in the old notebook and says the station log may explain the missing signal.","female_line":"मीरा कहती हैं: The log belongs to the station archive. We should check its register before opening the cabinet.","male_line":"मैं कहता हूँ: I will compare the cabinet number with the official inventory.","set":"hut","c":[["Verify the cabinet number and permission in the archive register","g4",3],["Ask Meera to explain the archive procedure first","g4",2]]},
			{"id":"g4","text":"Inside the authorised archive, the team finds a page removed from the station log. The binding and nearby pages are intact, but the missing page number is recorded in an old inventory.","female_line":"कव्या कहती हैं: Preserve the remaining pages and record the missing page number without guessing who removed it.","male_line":"मैं कहता हूँ: I will photograph the register entry and keep the original in place.","set":"hut","c":[["Document the gap and preserve the original register","g5",3],["Ask the archive keeper to make a verified copy","g5",2],["Remove the remaining pages to search elsewhere","g5",0]]},
			{"id":"g5","text":"Meera explains that the bell was silenced during an emergency maintenance check years ago. The record names two staff members, but one signature is unclear. Kavya recognises the handwriting and becomes uneasy.","female_line":"कव्या कहती हैं: I remember that night, but we must separate my memory from what the record proves.","male_line":"मैं कहता हूँ: We can listen to Kavya and label her account as an unverified recollection until it is checked.","set":"dawn","c":[["Invite Kavya to share her memory and record it as her account, not confirmed fact","g6",3],["Ask the lead ranger to arrange a private, supported interview","g6",2]]},
			{"id":"g6","text":"Kavya tells the team that the station had been closed during a severe storm. She had reported a damaged radio line, but the repair entry was never added to the public log. She kept a copy of the maintenance note at the regional office.","female_line":"कव्या कहती हैं: I should have reported the missing entry sooner. I am ready to show the maintenance note.","male_line":"मैं कहता हूँ: We should compare the note with the official record and let the investigation lead decide what it means.","set":"jungle","c":[["Retrieve the note through the authorised archive process and compare dates","g7",3],["Ask the regional office to verify the maintenance record independently","g7",2]]},
			{"id":"g7","text":"The maintenance note matches the date in the station register. It shows the bell was intentionally kept silent while the radio line was repaired, not to hide an incident. The missing page was removed later for a routine records transfer, but the transfer receipt was filed under the wrong station number.","female_line":"कव्या कहती हैं: The mystery has an answer. We should correct the index and make the record easy for the next team to find.","male_line":"मैं कहता हूँ: I will submit the verified correction and keep the original documents protected.","set":"dawn","c":[["Submit the verified correction, preserve the evidence and thank the station keeper","g8",3],["Ask the records team to review the filing process and publish the correction","g8",2]]},
			{"id":"g8","text":"The Northwatch bell rings once in the clear morning air. The team updates the station index and records the repaired radio line. Just before leaving, the radio operator receives a short signal carrying an old call sign: N-seven. Kavya says the bell mystery is clearer now, but the new message must be checked before anyone makes assumptions.","female_line":"कव्या कहती हैं: We have verified one part of the story. Let us record this new call sign and check it with the radio office.","male_line":"मैं कहता हूँ: I will write down the exact signal and prepare the next investigation with the team.","set":"dawn","c":[["Record the N-seven call sign and prepare for the next chapter","END",3],["Ask the radio office to verify the new message first","END",2]],"tip":"Preserve evidence, verify records and never treat an uncertain memory as proven fact."}
	],
	{
		"id": "northwatch_voice",
		"title": "Chapter Eight: The Voice Beyond the Bell",
		"summary": "Follow the Northwatch radio clue, meet the retired operator and uncover the final truth behind the silent bell.",
		"target_seconds": 10800.0,
		"setting": "autumn_forest",
		"start": "h1",
		"fact": "Reliable communication depends on clear records, verified identities and regular equipment checks.",
		"scenes": [
			{"id":"h1","text":"The morning after the bell rings, the regional ranger office receives another short signal from Northwatch. The voice repeats an old call sign: N-seven. Kavya recognises it, but asks the team to verify the source before drawing conclusions.","female_line":"कव्या कहती हैं: We have a clue, not an answer. Let us check the radio register and confirm the call sign first.","male_line":"मैं कहता हूँ: I will write down the exact words, the time and the receiving station.","set":"dawn","c":[["Compare the call sign with the original radio register","h2",3],["Ask the radio operator to verify the signal independently","h2",2]]},
			{"id":"h2","text":"The register links N-seven to Devendra Rao, a radio operator who worked at Northwatch many years ago. He retired after the storm season. Meera remembers that he kept a duplicate dispatch book.","female_line":"मीरा कहती हैं: We should contact Devendra through the ranger office, not search for him without permission.","male_line":"मैं कहता हूँ: I will ask the office to confirm his contact details and arrange a proper meeting.","set":"hut","c":[["Request an official contact and a meeting through the ranger office","h3",3],["Ask Meera to check the authorised staff directory","h3",2]]},
			{"id":"h3","text":"Meera brings the duplicate dispatch book from the archive. Its cover is sealed and its entry number matches the inventory. The team checks the seal and records the book's condition before opening it.","female_line":"मीरा कहती हैं: The seal and entry number match. We can open it under the archive procedure and keep every page in order.","male_line":"मैं कहता हूँ: I will record the book number and compare the dates without removing any page.","set":"hut","c":[["Verify the seal, log the book number and inspect it with Meera","h4",3],["Ask the archive lead to supervise the inspection","h4",2]]},
			{"id":"h4","text":"The dispatch book contains a maintenance entry signed by Devendra. It says the Northwatch bell was temporarily silenced while the emergency radio line was repaired, because a damaged circuit was causing false alerts. A note says the bell should be tested again after repairs.","female_line":"कव्या कहती हैं: This explains the safety decision, but we still need Devendra to confirm the record and the later radio signal.","male_line":"मैं कहता हूँ: I will keep the entry safe and ask the office to verify the repair date.","set":"dawn","c":[["Preserve the entry and request Devendra's confirmation through the office","h5",3],["Ask the radio team to compare the repair date with its service record","h5",2]]},
			{"id":"h5","text":"Devendra joins a scheduled call with the ranger office. He confirms that he authorised the temporary silence during the repair and recorded the decision. He explains that the later message was an old test recording replayed when the archive transmitter restarted.","female_line":"देवेंद्र कहते हैं: I should have made sure the follow-up test and public record were completed. I am glad the team checked before blaming anyone.","male_line":"मैं कहता हूँ: We should record Devendra's explanation and compare it with the dated service documents.","set":"hut","c":[["Record his account and compare it with the signed service documents","h6",3],["Ask the office to independently verify the transmitter restart","h6",2]]},
			{"id":"h6","text":"The service documents confirm the repair and show that the final bell test was postponed when the station closed. Kavya admits she was a trainee and believed the senior team had completed the follow-up. The missing transfer receipt explains why the test was never marked complete.","female_line":"कव्या कहती हैं: I trusted that the final check had been recorded. I will help correct the register and make the follow-up clear for everyone.","male_line":"मैं कहता हूँ: We can correct the record without hiding the missed check or accusing someone without evidence.","set":"autumn_forest","c":[["Add the verified follow-up note and record the missed test transparently","h7",3],["Ask the regional office to review the handover process and approve the correction","h7",2]]},
			{"id":"h7","text":"The authorised maintenance team checks the circuit, tests the radio and rings the Northwatch bell under the approved procedure. The sound carries across the ridge. The station now has a clear maintenance log, a working communication check and a named person responsible for the next inspection.","female_line":"कव्या कहती हैं: A mystery is useful only when we learn from it. We will keep the records clear and check the equipment on schedule.","male_line":"मैं कहता हूँ: I will add the test result, date and next inspection to the station register.","set":"dawn","c":[["Complete the inspection record and agree on the next scheduled check","h8",3],["Ask the ranger lead to review the new checklist with the whole team","h8",2]]},
			{"id":"h8","text":"At sunset, Kavya places the old notebook beside the corrected station register. The unknown voice was never a threat: it was an old test message, and the silent bell was part of a temporary safety repair whose final check had been missed. The team has restored the station and learned to verify every signal, every record and every assumption. The eight-chapter story is complete. Beyond Northwatch, the forest still holds new journeys.","female_line":"कव्या कहती हैं: Thank you for staying patient and checking the truth. Our next journeys will begin with the same care.","male_line":"मैं कहता हूँ: The Northwatch mystery is complete. Let us continue exploring and protecting the forest.","set":"dawn","c":[["Finish the Northwatch journal and begin an endless forest journey","END",3],["Thank the team and prepare for the next adventure","END",2]],"tip":"Verify messages, preserve records, admit missed checks and never accuse someone before the evidence is clear."}
	},
]
 
 
const EXPANSIONS: Array = [
	[
		{"id":"a11","text":"The morning trail opens into a quiet forest loop beside the river. Kavya asks you to lead a nature detective walk. The group hears three bird calls and finds fresh tracks in damp soil.","female_line":"कव्या कहती हैं: Observe from the marked trail, note the clues, and compare them with the ranger guide.","male_line":"मैं कहता हूँ: Ask Kavya to explain how tracks and calls help identify wildlife.","set":"jungle","c":[["Observe from the marked trail, note the clues, and compare them with the ranger guide.","a12",3],["Ask Kavya to explain how tracks and calls help identify wildlife.","a12",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"a12","text":"A wooden footbridge has a loose plank. A school group is approaching from the other side.","female_line":"कव्या कहती हैं: Close the bridge, place a warning marker, and report it to Kavya.","male_line":"मैं कहता हूँ: Keep everyone back while Kavya checks the bridge from safe ground.", "set": "bamboo_grove","c":[["Close the bridge, place a warning marker, and report it to Kavya.","a13",3],["Keep everyone back while Kavya checks the bridge from safe ground.","a13",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"a13","text":"The map shows two paths, but one trail marker is missing. Tara thinks the shorter path must be better.","female_line":"कव्या कहती हैं: Return to the last known marker and check the official route map together.","male_line":"मैं कहता हूँ: Ask the group to wait while you confirm the route with the ranger station.","set":"jungle","c":[["Return to the last known marker and check the official route map together.","a14",3],["Ask the group to wait while you confirm the route with the ranger station.","a14",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"a14","text":"A deer appears between the trees. Tara wants to follow it to see where it goes.","female_line":"कव्या कहती हैं: Watch quietly from a distance and let the deer choose its own path.","male_line":"मैं कहता हूँ: Record the sighting without approaching the animal.","set":"jungle","c":[["Watch quietly from a distance and let the deer choose its own path.","a15",3],["Record the sighting without approaching the animal.","a15",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"a15","text":"At a river bend, the water is cloudy after overnight rain. Veer asks whether it is safe to drink.","female_line":"कव्या कहती हैं: Explain that clear or cloudy appearance cannot prove water is safe; use the treated supply.","male_line":"मैं कहता हूँ: Ask Kavya to show the group how to check an approved drinking-water source.","set":"river","c":[["Explain that clear or cloudy appearance cannot prove water is safe; use the treated supply.","a16",3],["Ask Kavya to show the group how to check an approved drinking-water source.","a16",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"a16","text":"The walk has taken longer than expected. Some students are tired, and the return route is still ahead.","female_line":"कव्या कहती हैं: Plan a rest in shade, check water supplies, and agree on a safe return time.","male_line":"मैं कहता हूँ: Ask each person how they are feeling before choosing the pace.","set":"dawn","c":[["Plan a rest in shade, check water supplies, and agree on a safe return time.","a17",3],["Ask each person how they are feeling before choosing the pace.","a17",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"a17","text":"Back at the ranger station, Tara adds a new page to the nature journal. She calls it 'Things we noticed by slowing down.'","female_line":"कव्या कहती हैं: Add the group's observations and one question for the next nature walk.","male_line":"मैं कहता हूँ: Share one discovery with the group and thank everyone for helping.","set":"dawn","c":[["Add the group's observations and one question for the next nature walk.","END",3],["Share one discovery with the group and thank everyone for helping.","END",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"}
	],
	[
		{"id":"b11","text":"Kavya leads the team along a forest path above the river. The waterfall sounds different today, and the viewing deck is quieter than usual.","female_line":"कव्या कहती हैं: Compare the sound and water level from the approved viewing point and record the change.","male_line":"मैं कहता हूँ: Ask the ranger to explain how rainfall upstream affects the waterfall.","set":"jungle","c":[["Compare the sound and water level from the approved viewing point and record the change.","b12",3],["Ask the ranger to explain how rainfall upstream affects the waterfall.","b12",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"b12","text":"A small stream joins the river below the falls. Veer notices that leaves gather where the two flows meet.","female_line":"कव्या कहती हैं: Trace the stream on the map and observe the meeting point from firm ground.","male_line":"मैं कहता हूँ: Ask Kavya how small streams feed a larger river.","set":"river","c":[["Trace the stream on the map and observe the meeting point from firm ground.","b13",3],["Ask Kavya how small streams feed a larger river.","b13",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"b13","text":"A visitor sign has faded. The arrow could lead people towards a closed slippery ledge.","female_line":"कव्या कहती हैं: Replace it with a clear temporary notice and request a permanent sign.","male_line":"मैं कहता हूँ: Guide visitors verbally and ask the ranger team to repair the sign.", "set": "sunset_ridge","c":[["Replace it with a clear temporary notice and request a permanent sign.","b14",3],["Guide visitors verbally and ask the ranger team to repair the sign.","b14",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"b14","text":"A family has brought snacks, and wrappers are beginning to collect near the forest edge.","female_line":"कव्या कहती हैं: Sort clean waste into the correct bins and explain why litter harms wildlife.","male_line":"मैं कहता हूँ: Invite the family to join a short clean-up from the marked path.","set":"jungle","c":[["Sort clean waste into the correct bins and explain why litter harms wildlife.","b15",3],["Invite the family to join a short clean-up from the marked path.","b15",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"b15","text":"The water gauge is higher than yesterday. The team needs a reliable reading without approaching the water.","female_line":"कव्या कहती हैं: Read the gauge from its safe platform and record the time and date.","male_line":"मैं कहता हूँ: Ask Kavya to verify the reading before updating the visitor notice.","set":"river","c":[["Read the gauge from its safe platform and record the time and date.","b16",3],["Ask Kavya to verify the reading before updating the visitor notice.","b16",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"b16","text":"A visitor is upset because the lower pool is closed. They say the water looks calm.","female_line":"कव्या कहती हैं: Explain the reason kindly and suggest the upper viewing deck as an alternative.","male_line":"मैं कहता हूँ: Listen to the concern, then ask the ranger to answer any further questions.","set":"waterfall","c":[["Explain the reason kindly and suggest the upper viewing deck as an alternative.","b17",3],["Listen to the concern, then ask the ranger to answer any further questions.","b17",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"b17","text":"At dusk, the team hears birds settling in the trees. Kavya asks what makes the waterfall area a habitat, not just a view.","female_line":"कव्या कहती हैं: Describe how water, plants, insects, and birds depend on one another.","male_line":"मैं कहता हूँ: Listen quietly and record one thing you want to learn next.","set":"dawn","c":[["Describe how water, plants, insects, and birds depend on one another.","END",3],["Listen quietly and record one thing you want to learn next.","END",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"}
	],
	[
		{"id":"c13","text":"The rescue team begins a new training day with a walk along the forest ridge above the river. Kavya says every rescue begins with preparation.","female_line":"कव्या कहती हैं: Check the route, team roles, communication plan, and meeting point.","male_line":"मैं कहता हूँ: Ask the rescue leader to review the plan before anyone moves.","set":"jungle","c":[["Check the route, team roles, communication plan, and meeting point.","c14",3],["Ask the rescue leader to review the plan before anyone moves.","c14",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"c14","text":"A small bird calls from reeds on the far bank. It may be separated from its nest, but the reeds are difficult to reach.","female_line":"कव्या कहती हैं: Observe from a distance and inform the wildlife volunteer.","male_line":"मैं कहता हूँ: Keep the area quiet and wait for trained help to assess the situation.", "set": "crystal_lake","c":[["Observe from a distance and inform the wildlife volunteer.","c15",3],["Keep the area quiet and wait for trained help to assess the situation.","c15",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"c15","text":"Two river maps show different channels. Their dates are several years apart.","female_line":"कव्या कहती हैं: Check the dates and compare both maps with current ranger information.","male_line":"मैं कहता हूँ: Ask the local ranger which map is approved for today's conditions.","set":"river","c":[["Check the dates and compare both maps with current ranger information.","c16",3],["Ask the local ranger which map is approved for today's conditions.","c16",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"c16","text":"A branch has cracked above the forest trail. The path is still open, but the team can hear it creaking.","female_line":"कव्या कहती हैं: Move everyone away, close the path, and report the location.","male_line":"मैं कहता हूँ: Wait at a safe distance for the ranger team to assess the tree.","set":"jungle","c":[["Move everyone away, close the path, and report the location.","c17",3],["Wait at a safe distance for the ranger team to assess the tree.","c17",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"c17","text":"A trainee asks whether courage means attempting a rescue without help.","female_line":"कव्या कहती हैं: Explain that trained teams, equipment, communication, and knowing your limits are essential.","male_line":"मैं कहता हूँ: Tell them that asking for help is a responsible decision.","set":"river","c":[["Explain that trained teams, equipment, communication, and knowing your limits are essential.","c18",3],["Tell them that asking for help is a responsible decision.","c18",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"c18","text":"Grandmother Sita joins the training group. She asks whether the plan will work for people who walk more slowly or need spoken directions.","female_line":"कव्या कहती हैं: Add rest points, accessible routes, clear spoken directions, and support contacts.","male_line":"मैं कहता हूँ: Ask each person what help or information would make the route easier.","set":"jungle","c":[["Add rest points, accessible routes, clear spoken directions, and support contacts.","c19",3],["Ask each person what help or information would make the route easier.","c19",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"c19","text":"The river becomes quiet in the evening. The team reviews the exercise and notices that one observation is still uncertain.","female_line":"कव्या कहती हैं: Keep the uncertainty in the report and plan a safe follow-up check.","male_line":"मैं कहता हूँ: Ask Kavya to review the notes before the report is shared.","set":"dawn","c":[["Keep the uncertainty in the report and plan a safe follow-up check.","c20",3],["Ask Kavya to review the notes before the report is shared.","c20",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"c20","available_actions":["rescue","interact"],"text":"During a supervised river-safety exercise, a volunteer slips from the bank into a moving channel. They are struggling to reach the shore. You are on firm ground, a trained rescue team is nearby, and a rescue line is ready.","female_line":"कव्या कहती हैं: Stay on firm ground, call the trained rescue team and throw the rescue line only when it is safe.","male_line":"मैं कहता हूँ: Alert the responders, keep the bank clear and never become a second person in danger.","set":"crystal_lake","c":[["Call the trained rescue team and throw the rescue line from the firm bank","c21",3],["Call emergency services, alert the crew and keep everyone back","c21",2],["Jump into moving water without training or rescue equipment","c21",0],["Ignore the person and walk away","c21",0]],"tip":"In real moving water, call emergency services and trained rescuers. Use a safe reach-or-throw aid from firm ground. Do not enter dangerous water yourself."},
		{"id":"c21","text":"The trained team reaches the volunteer and takes over the rescue. Kavya gathers everyone on safe ground. The exercise ends with one clear lesson: a fast, safe call for help can protect both the person in danger and the rescuer.","female_line":"कव्या कहती हैं: Helping quickly does not mean taking an unsafe risk. Call trained rescuers and use safe equipment.","male_line":"मैं कहता हूँ: मैं घटना दर्ज करता हूँ और सभी को सुरक्षित बचाव के नियम याद दिलाता हूँ।","set":"crystal_lake","c":[["Record the lesson and review the rescue plan with Kavya","END",3],["Share the safe-rescue rule with the team","END",2]],"tip":"The safest response protects the person in danger without creating another casualty."}
	],
	[
		{"id":"d11","text":"The storm has passed, but the forest trail is wet. Kavya asks you to guide the group back without rushing.","female_line":"कव्या कहती हैं: Check the route and use firm marked ground while staying together.","male_line":"मैं कहता हूँ: Ask the ranger to inspect the trail before the group moves.", "set": "autumn_forest","c":[["Check the route and use firm marked ground while staying together.","d12",3],["Ask the ranger to inspect the trail before the group moves.","d12",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"d12","text":"A stream has spread across a low section of the path. The water looks shallow, but the ground beneath it is hidden.","female_line":"कव्या कहती हैं: Close the flooded section and use the signed upper route.","male_line":"मैं कहता हूँ: Wait for a ranger to confirm the alternative route.","set":"river","c":[["Close the flooded section and use the signed upper route.","d13",3],["Wait for a ranger to confirm the alternative route.","d13",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"d13","text":"Two families speak different languages. Both need to understand the return plan.","female_line":"कव्या कहती हैं: Use a simple map, short sentences, and gestures, then check that each family understands.","male_line":"मैं कहता हूँ: Ask a trusted interpreter to help explain the plan.","set":"jungle","c":[["Use a simple map, short sentences, and gestures, then check that each family understands.","d14",3],["Ask a trusted interpreter to help explain the plan.","d14",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"d14","text":"A child asks why lightning is seen before thunder is heard.","female_line":"कव्या कहती हैं: Explain that light travels much faster than sound, then invite the child to count the delay from a safe shelter.","male_line":"मैं कहता हूँ: Ask the child what they noticed and explain the science together.","set":"storm","c":[["Explain that light travels much faster than sound, then invite the child to count the delay from a safe shelter.","d15",3],["Ask the child what they noticed and explain the science together.","d15",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"d15","text":"A dry patch beneath a tree looks comfortable, but the designated sturdy shelter is nearby.","female_line":"कव्या कहती हैं: Continue to the official shelter and keep the group together.","male_line":"मैं कहता हूँ: Ask the ranger to guide everyone to the shelter.","set":"jungle","c":[["Continue to the official shelter and keep the group together.","d16",3],["Ask the ranger to guide everyone to the shelter.","d16",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"d16","text":"A floating branch is caught against a river marker. The team needs to report it without approaching the water.","female_line":"कव्या कहती हैं: Record the location from shore and notify the river team.","male_line":"मैं कहता हूँ: Ask Kavya to inspect it from the marked platform.","set":"river","c":[["Record the location from shore and notify the river team.","d17",3],["Ask Kavya to inspect it from the marked platform.","d17",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"d17","text":"Mini worries that another storm will come. Her father asks how to help her feel prepared without making promises.","female_line":"कव्या कहती हैं: Explain the family plan and let Mini ask questions.","male_line":"मैं कहता हूँ: Practise finding the family meeting point together.","set":"hut","c":[["Explain the family plan and let Mini ask questions.","END",3],["Practise finding the family meeting point together.","END",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"}
	],
	[
		{"id":"e11","text":"Kavya takes you along a quiet river trail to study how the forest is recovering after the storm.","female_line":"कव्या कहती हैं: Observe the bank from firm ground and note where soil has moved.","male_line":"मैं कहता हूँ: Ask the ranger to show the approved observation points.","set":"river","c":[["Observe the bank from firm ground and note where soil has moved.","e12",3],["Ask the ranger to show the approved observation points.","e12",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"e12","text":"Young plants grow beside older trees. The group wonders why a forest needs different kinds of plants.","female_line":"कव्या कहती हैं: Discuss shade, soil protection, food, and shelter for wildlife.","male_line":"मैं कहता हूँ: Compare leaf shapes and ask the forest guide about local species.", "set": "mountain","c":[["Discuss shade, soil protection, food, and shelter for wildlife.","e13",3],["Compare leaf shapes and ask the forest guide about local species.","e13",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"e13","text":"A stream looks clear after the rain. Arun asks whether it is safe to drink.","female_line":"कव्या कहती हैं: Explain that appearance alone cannot show whether water is safe; use an approved treated supply.","male_line":"मैं कहता हूँ: Ask Kavya to explain safe water treatment and storage.","set":"river","c":[["Explain that appearance alone cannot show whether water is safe; use an approved treated supply.","e14",3],["Ask Kavya to explain safe water treatment and storage.","e14",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"e14","text":"Volunteers want to plant every sapling in a straight line beside the river.","female_line":"कव्या कहती हैं: Follow local forest guidance and keep planting away from unstable banks.","male_line":"मैं कहता हूँ: Ask the forest team to mark suitable planting places.","set":"jungle","c":[["Follow local forest guidance and keep planting away from unstable banks.","e15",3],["Ask the forest team to mark suitable planting places.","e15",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"e15","text":"Fresh animal tracks cross the mud. Arun wants to follow them into the bushes.","female_line":"कव्या कहती हैं: Photograph or sketch the tracks from the path and ask a wildlife expert.","male_line":"मैं कहता हूँ: Compare the tracks with a ranger field guide without following them.","set":"jungle","c":[["Photograph or sketch the tracks from the path and ask a wildlife expert.","e16",3],["Compare the tracks with a ranger field guide without following them.","e16",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"e16","text":"Some collected waste is sharp, dirty, or unidentified.","female_line":"कव्या कहती हैं: Leave unknown and sharp items for trained staff; sort only clean known recyclables.","male_line":"मैं कहता हूँ: Mark the location and ask the clean-up lead to arrange safe collection.","set":"river","c":[["Leave unknown and sharp items for trained staff; sort only clean known recyclables.","e17",3],["Mark the location and ask the clean-up lead to arrange safe collection.","e17",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"e17","text":"Two volunteers remember the same event differently. Their notes do not agree.","female_line":"कव्या कहती हैं: Keep both notes and arrange a careful recheck instead of choosing a favourite story.","male_line":"मैं कहता हूँ: Ask another team to verify the location and time.","set":"dawn","c":[["Keep both notes and arrange a careful recheck instead of choosing a favourite story.","END",3],["Ask another team to verify the location and time.","END",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"}
	],
	[
		{"id":"f7","text":"The radio message has left the team with one question: who knows about Northwatch? Kavya asks you to review the six marks before anyone travels.","female_line":"कव्या कहती हैं: Compare the marks with the archived map and write down every difference.","male_line":"मैं कहता हूँ: Ask the archive keeper to verify the marks against the original register.","set":"jungle","c":[["Compare the marks with the archived map and write down every difference.","f8",3],["Ask the archive keeper to verify the marks against the original register.","f8",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"f8","text":"A new message arrives, but the signal is weak. Only a few words are clear: 'river... bell... north path'.","female_line":"कव्या कहती हैं: Record only the words actually heard and request a second verified transmission.","male_line":"मैं कहता हूँ: Ask the radio operator to check the equipment and signal log.","set":"river","c":[["Record only the words actually heard and request a second verified transmission.","f9",3],["Ask the radio operator to check the equipment and signal log.","f9",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"f9","text":"The team walks a familiar forest loop to check whether any new marker has appeared. A bird call repeats three times near a wooden post.","female_line":"कव्या कहती हैं: Observe from the marked path and compare the post with the official trail map.","male_line":"मैं कहता हूँ: Ask Kavya to photograph the marker and send it to the ranger office.", "set": "forest_night","c":[["Observe from the marked path and compare the post with the official trail map.","f10",3],["Ask Kavya to photograph the marker and send it to the ranger office.","f10",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"f10","text":"At the river station, the bell rope is dry, but the bell has a fresh mark matching the symbol in the old notebook.","female_line":"कव्या कहती हैं: Photograph the mark, note the time, and leave the bell untouched until the ranger team arrives.","male_line":"मैं कहता हूँ: Ask the station keeper to confirm who last inspected the bell.","set":"river","c":[["Photograph the mark, note the time, and leave the bell untouched until the ranger team arrives.","f11",3],["Ask the station keeper to confirm who last inspected the bell.","f11",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"f11","text":"Kavya finally explains that she visited Northwatch as a trainee, but she does not remember the station keeper's name.","female_line":"कव्या कहती हैं: Listen without interrupting and record what she remembers as her account, not as confirmed fact.","male_line":"मैं कहता हूँ: Ask whether she is comfortable sharing the memory with the authorised investigator.","set":"hut","c":[["Listen without interrupting and record what she remembers as her account, not as confirmed fact.","f12",3],["Ask whether she is comfortable sharing the memory with the authorised investigator.","f12",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"f12","text":"The regional ranger office confirms that the seventh mark is real, but warns the team not to approach Northwatch until the route is checked.","female_line":"कव्या कहती हैं: Prepare a daylight visit plan with trained rangers, a verified route, and clear communication.","male_line":"मैं कहता हूँ: Ask the regional team what information must be checked before travel.","set":"jungle","c":[["Prepare a daylight visit plan with trained rangers, a verified route, and clear communication.","f13",3],["Ask the regional team what information must be checked before travel.","f13",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"},
		{"id":"f13","text":"At sunrise, the radio speaks once more: 'You found the bell. Now find the person who kept it silent.' Kavya looks at the empty name field in the old register.","female_line":"कव्या कहती हैं: Save the evidence and wait for the authorised team; the next clue must be checked safely.","male_line":"मैं कहता हूँ: Write the exact message in the log and ask the ranger office to arrange the next investigation.","set":"dawn","c":[["Save the evidence and wait for the authorised team; the next clue must be checked safely.","END",3],["Write the exact message in the log and ask the ranger office to arrange the next investigation.","END",2]],"tip":"रुककर जानकारी जाँचें, समूह को सुरक्षित रखें और जरूरत पड़ने पर प्रशिक्षित रेंजर से मदद लें।"}
	],
	[],
	[]
]


const EXTRA_STORIES: Array = [
	{
		"id": "mountain_pass_rescue",
		"title": "Mountain Pass Rescue",
		"summary": "Cross a high mountain trail with your companion, protect stranded hikers and guide a wildlife rescue team.",
		"target_seconds": 10800.0,
		"setting": "mountain",
		"start": "m1",
		"fact": "Mountain weather can change quickly. A marked route, warm layers and a clear turnaround plan help keep hikers safe.",
		"scenes": [
			{"id":"m1","set":"mountain","text":"Morning sunlight reaches the high ridge. {PLAYER} and your companion join the mountain ranger team at a trail shelter. A radio report says two hikers have missed a turn near the old stone bridge. The wind is growing colder.","female_line":"पहाड़ों में मौसम तेजी से बदल सकता है। पहले रास्ते और मौसम की जानकारी जाँचते हैं।","male_line":"मैं नक्शा और रेडियो जाँचता हूँ। हम सुरक्षित रास्ते से ही आगे बढ़ेंगे।","c":[["Check the marked route, weather report and emergency supplies","m2",3],["Ask the ranger for the latest trail update","m2",2],["Start climbing without checking the weather","m2",0]],"tip":"Check mountain weather and tell someone your route before setting out."},
			{"id":"m2","set":"mountain","text":"The path divides. One route follows a marked ridge with a handrail. The shorter route crosses a loose scree slope. your companion spots fresh footprints near the safe trail.","female_line":"ढीली चट्टानों वाला छोटा रास्ता जोखिम भरा है। हम चिह्नित रास्ते पर रहेंगे।","male_line":"मैं पैरों के निशान की जानकारी रेंजर को देता हूँ, लेकिन रास्ते से नहीं हटूँगा।","c":[["Follow the marked ridge and report the footprints","m3",3],["Pause and ask the ranger to confirm the route","m3",2],["Take the loose scree shortcut","m3",0]],"tip":"Loose rock slopes can shift. Stay on marked trails."},
			{"id":"m3","set":"mountain","text":"A Himalayan monal calls from a distant rocky ledge. Below it, a Himalayan tahr herd moves across the slope. your companion reminds the team not to approach or feed wildlife.","female_line":"वन्यजीवों को दूर से देखना चाहिए। उन्हें खाना देना या उनके पास जाना ठीक नहीं है।","male_line":"मैं दूर से तस्वीर दर्ज करता हूँ और झुंड को रास्ता पार करने का समय देता हूँ।","c":[["Wait quietly at a safe distance until the animals move away","m4",3],["Record the sighting from the marked path","m4",2],["Move closer to get a better photograph","m4",0]],"tip":"Observe mountain wildlife quietly from a safe distance."},
			{"id":"m4","set":"mountain","text":"The radio crackles. The missing hikers have reached a small rest shelter, but one person has a twisted ankle. The ranger asks your team to bring the first-aid kit and warm blanket.","female_line":"हम घायल व्यक्ति को अनावश्यक रूप से नहीं चलाएँगे। प्रशिक्षित रेंजर की मदद से प्राथमिक सहायता देंगे।","male_line":"मैं गर्म कंबल और प्राथमिक उपचार किट तैयार करता हूँ।","c":[["Confirm the shelter location and take the first-aid kit with a trained ranger","m5",3],["Ask the ranger to guide the safest approach","m5",2],["Tell the hikers to walk down alone","m5",0]],"tip":"For a serious injury, keep the person comfortable and seek trained help."},
			{"id":"m5","set":"mountain","text":"A light snow shower begins. The ridge becomes slippery, and the team receives a warning to avoid the exposed summit route. your companion finds the lower sheltered path on the map.","female_line":"बर्फ और तेज हवा में खुली चोटी की ओर नहीं जाएँगे। नीचे का सुरक्षित रास्ता चुनते हैं।","male_line":"मैं सभी सदस्यों की गिनती करता हूँ और रेंजर से रास्ते की पुष्टि लेता हूँ।","c":[["Use the lower sheltered route and keep the group together","m6",3],["Wait inside the marked shelter for the ranger update","m6",2],["Continue toward the exposed summit","m6",0]],"tip":"Turn back or shelter when conditions make a route unsafe."},
			{"id":"m6","set":"mountain","text":"At the rest shelter, the injured hiker is calm and warm. The trained ranger checks the ankle and arranges a supported descent. A second radio call reports a snow leopard far across the valley.","female_line":"हिम तेंदुए को दूर से ही देखेंगे। घायल यात्री की मदद पहले पूरी करते हैं।","male_line":"मैं रास्ता खाली रखता हूँ और रेस्क्यू टीम को उतरने में मदद करता हूँ।","c":[["Give the rescue team space and guide the group along the marked descent","m7",3],["Record the distant wildlife sighting after the rescue is underway","m7",2],["Leave the injured hiker to follow the animal","m7",0]],"tip":"People in need come first; never approach or pursue wild predators."},
			{"id":"m7","set":"mountain","text":"The hikers reach the base shelter safely. your companion checks the team list while the ranger records the weather change and trail condition. The mountain monal calls again from the ridge.","female_line":"सब सुरक्षित पहुँच गए। अब मौसम और रास्ते की स्थिति का रिकॉर्ड पूरा करते हैं।","male_line":"मैं रेस्क्यू का विवरण दर्ज करता हूँ और अगली टीम के लिए चेतावनी लगाता हूँ।","c":[["Complete the rescue report and close the unsafe upper route until it is checked","m8",3],["Thank the team and confirm the hikers have support","m8",2]],"tip":"A clear incident report helps the next team make safer decisions."},
			{"id":"m8","set":"dawn","text":"The clouds begin to clear. The hikers are safe, the wildlife has been left undisturbed, and the ranger team has marked the route for inspection. your companion smiles: another careful mission completed together.","female_line":"आज हमने मिलकर लोगों की मदद की और वन्यजीवों का सम्मान भी रखा।","male_line":"यह अभियान टीमवर्क, धैर्य और सही निर्णय की अच्छी सीख है।","c":[["Save the mountain trail report and return with the ranger team","END",3],["Rest at the base shelter before the next assignment","END",2]],"tip":"Good mountain rescue work protects people, wildlife and the environment."}
		]
	},
	{
		"id": "verdant_signal",
		"title": "Jungle Survival: The Verdant Signal",
		"summary": "A strange energy wakes beneath the ancient jungle. Kuldeep and your companion uncover a living power, protect the forest and stop the Iron Veil from turning the canopy into a weapon.",
		"target_seconds": 14400.0,
		"setting": "jungle",
		"start": "vg1",
		"fact": "Forests are connected living systems. Healthy roots, soil, water, fungi, insects and trees support one another.",
		"scenes": [
			{"id":"vg1","set":"jungle","text":"A green aurora ripples above the Sal forest. {PLAYER}, known in the ranger network as your companion's Guardian, arrives with your companion, your trusted protector and field partner. A tremor opens a narrow passage beneath an ancient banyan. A warm green crystal beats like a quiet heart. When you reach toward it, light travels through the roots and forms a protective mark on your wrist. your companion's wrist device lights up too: the forest has chosen two guardians, not one.","female_line":"यह शक्ति किसी को नुकसान पहुँचाने के लिए नहीं है। पहले समझते हैं कि जंगल हमें क्या बता रहा है।","male_line":"मैं इस ऊर्जा को नियंत्रित करना सीखूँगा। तुम्हारी साथी, तुम मेरे साथ रहना।","c":[["Study the crystal from a safe distance and let your companion scan its pulse","vg2",3],["Record the symbols and ask the ranger station for old forest maps","vg2",2],["Grab the crystal before checking the unstable roots","vg2",1]],"tip":"An unknown discovery deserves patience, observation and a safe plan."},
			{"id":"vg2","set":"jungle","text":"The crystal releases a ring of emerald light. Vines rise from the soil and form a short bridge over a broken trail. Your first ability awakens: Root Pulse, a wave that can push danger away and reveal the forest's hidden signals. your companion tests her own Aegis Pulse and creates a brief protective field around you. Her field device detects an illegal signal deeper in the jungle.","female_line":"तुम्हारी Root Pulse और मेरी Aegis Shield साथ काम कर सकती हैं। मैं तुम्हारी सुरक्षा का ध्यान रखूँगी।","male_line":"अब हमारे पास नई शक्ति है, लेकिन हमें इसे सोच-समझकर इस्तेमाल करना होगा।","c":[["Use Root Pulse gently to stabilise the vine bridge","vg3",3],["Ask your companion to shield the group while you test one short pulse","vg3",2],["Release a full burst without checking the bridge","vg3",1]],"tip":"A new ability is safest when tested gradually and with a teammate."},
			{"id":"vg3","set":"jungle","text":"The signal leads to a clearing where an Iron Veil drone is mapping rare trees. Its operators have left a tracking beacon near a nesting site. Your second ability awakens: Vine Dash, a fast but controlled burst that follows the safe path. your companion marks the drone's blind side and stays close as your protector.","female_line":"ड्रोन को रोकना है, लेकिन घोंसले और आसपास के जीवों को कोई नुकसान नहीं होना चाहिए।","male_line":"मैं Vine Dash से सुरक्षित रास्ते से पहुँचूँगा। तुम पीछे से उसकी दिशा पर नज़र रखना।","c":[["Use Vine Dash along the marked trail and disable the beacon","vg4",3],["Let your companion distract the drone while you remove its power cell","vg4",2],["Sprint through the nesting area and risk disturbing the birds","vg4",1]],"tip":"Speed is useful only when you remain aware of people, animals and the route."},
			{"id":"vg4","set":"jungle","text":"The Iron Veil poacher crew returns with a heavy forest machine. It tears through saplings and blocks the ranger route. Your third ability awakens: Bark Shield, a living energy layer that absorbs part of an incoming impact for a short time. your companion activates her Aegis field and guides a group of frightened deer away from the machine.","female_line":"ढाल कुछ समय ही रहेगी। मशीन के रास्ते से हटकर उसके नियंत्रण पैनल तक पहुँचना होगा।","male_line":"मैं Bark Shield से बचाव करूँगा और मशीन को बंद करने का मौका खोजूँगा।","c":[["Raise Bark Shield, then approach the control panel from behind cover","vg5",3],["Coordinate with your companion and the rangers to isolate the machine","vg5",2],["Stand directly in front of the moving machine","vg5",1]],"tip":"A shield is temporary protection, not a reason to ignore cover or distance."},
			{"id":"vg5","set":"jungle","text":"The machine's signal disappears underground. Your fourth ability awakens: Echo Sense. A quiet pulse maps nearby movement, hidden paths and living signals without harming them. It reveals a tunnel beneath the roots and a trapped ranger beacon. your companion's Aegis display identifies a safe route and warns that the tunnel roof is weak.","female_line":"Echo Sense ने रास्ता दिखा दिया है। मैं कमजोर छत को चिन्हित करूँगी और तुम्हारे साथ चलूँगी।","male_line":"मैं संकेतों का पीछा करूँगा, लेकिन कमजोर हिस्से से दूर रहूँगा।","c":[["Use Echo Sense to map the stable tunnel and recover the ranger beacon","vg6",3],["Ask your companion to scan the roof while you mark the safe route","vg6",2],["Enter the unmarked tunnel without checking the roof","vg6",1]],"tip":"Information powers help most when their warnings are followed."},
			{"id":"vg6","set":"jungle","text":"The tunnel opens into a vast canopy ravine. The Iron Veil leader is moving a captured rescue vehicle toward an old research tower. Your fifth ability awakens: Canopy Leap, a powerful jump that can cross a gap when the landing zone is clear. your companion stays at your side, creates an Aegis platform for the landing and keeps the rescue channel open.","female_line":"मैं तुम्हारे उतरने की जगह सुरक्षित करूँगी। छलाँग तभी लगाना जब मैं संकेत दूँ।","male_line":"तुम्हारी सुरक्षा के बिना मैं आगे नहीं बढ़ूँगा। हम साथ ही इस रास्ते को पार करेंगे।","c":[["Wait for your companion's safe-landing signal, then use Canopy Leap","vg7",3],["Use the marked rope bridge with your companion as backup","vg7",2],["Leap before checking the landing area","vg7",1]],"tip":"A spectacular move still needs a clear landing and a trusted spotter."},
			{"id":"vg7","set":"jungle","text":"At the research tower, the Iron Veil leader activates a giant pulse engine. It is pulling energy from the forest and frightening the animals. Your abilities now combine: Root Pulse reveals the engine's weak points, Bark Shield protects the team, Echo Sense finds the control path and your companion's Aegis field holds the unstable platform steady. The final confrontation begins, but the goal is to shut down the engine and stop the crew—not destroy the forest.","female_line":"मैं Aegis Shield संभालूँगी। तुम नियंत्रण को बंद करो। हम किसी निर्दोष को पीछे नहीं छोड़ेंगे।","male_line":"हमारी शक्तियाँ मिलकर काम करेंगी। जंगल को बचाना ही असली जीत है।","c":[["Combine Echo Sense and Root Pulse to shut down the engine safely","vg8",3],["Let your companion hold the shield while the ranger team secures the crew","vg8",2],["Overload the engine without checking the forest roots","vg8",1]],"tip":"The strongest victory protects the people, the wildlife and the place itself."},
			{"id":"vg8","set":"dawn","text":"The pulse engine falls silent for good. The Iron Veil operation is dismantled and its crew is handed to the forest rangers. The rescue vehicle is returned, the animals move safely back into the canopy and the ancient banyan's root network begins to glow with a steady, peaceful light. Your your companion's Guardian insignia now carries the Verdant mark, while your companion receives the Aegis Protector emblem. The forest has not made you its ruler; it has trusted you to be its guardian. At the ranger station, the team records the restored forest network and recognises you as its first Canopy Guardian. Your first great guardian journey is complete; the open jungle remains ready for future missions.","female_line":"हमने मिलकर जंगल को बचाया। मैं तुम्हारी साथी और प्रोटेक्टर बनी रहूँगी—हर मिशन में।","male_line":"यह सिर्फ शुरुआत है। जब तक जंगल को हमारी जरूरत है, हम साथ रहेंगे।","c":[["Close the final mission and save the restored forest network report","END",3],["Return to the ranger station with your companion and receive the Canopy Guardian insignia","END",2]],"tip":"A true guardian uses power with responsibility and never leaves a teammate behind."}
		]
	}

]

# The player now follows one continuous campaign. The original authored
# adventures are retained as sequential operation chapters inside that story.
static func _legacy_count() -> int:
	return STORIES.size() + EXTRA_STORIES.size()


static func count() -> int:
	return 1


static func _get_legacy_story(index: int) -> Dictionary:
	var i: int = clampi(index, 0, _legacy_count() - 1)
	if i >= STORIES.size():
		return EXTRA_STORIES[i - STORIES.size()].duplicate(true)
	var s: Dictionary = STORIES[i].duplicate(true)
	s["scenes"] = s["scenes"].duplicate(true)
	s["scenes"].append_array(EXPANSIONS[i])
	return s


static func _build_main_campaign() -> Dictionary:
	var campaign := {
		"id": "unified_guardian_campaign",
		"title": "Jungle Survivor: The Verdant Signal",
		"summary": "One continuous journey: investigate a mysterious signal, protect communities, rescue missing people, stop hostile operations and uncover the force threatening the living world.",
		"target_seconds": 0.0,
		"setting": "jungle",
		"start": "",
		"fact": "Every region is connected. The choices made in one operation can affect the safety and resources available in the next.",
		"scenes": []
	}
	var chapters: Array[Dictionary] = []
	for chapter_index in range(_legacy_count()):
		var chapter := _get_legacy_story(chapter_index)
		var chapter_scenes: Array = chapter.get("scenes", []).duplicate(true)
		if chapter_scenes.is_empty():
			continue
		var id_map: Dictionary = {}
		for scene in chapter_scenes:
			var old_id := String(scene.get("id", ""))
			id_map[old_id] = "chapter_%02d_%s" % [chapter_index + 1, old_id]
		for scene_index in range(chapter_scenes.size()):
			var scene: Dictionary = chapter_scenes[scene_index]
			var old_id := String(scene.get("id", ""))
			scene["id"] = String(id_map.get(old_id, "chapter_%02d_scene_%03d" % [chapter_index + 1, scene_index + 1]))
			scene["campaign_chapter"] = chapter_index + 1
			scene["campaign_chapter_title"] = String(chapter.get("title", "Field Operation"))
			var choices: Array = scene.get("c", []).duplicate(true)
			for choice_index in range(choices.size()):
				var choice: Array = choices[choice_index].duplicate(true)
				var next_id := String(choice[1])
				if next_id == "END":
					if chapter_index + 1 < _legacy_count():
						choice[1] = "campaign_transition_%02d" % [chapter_index + 1]
					else:
						choice[1] = "campaign_operation_01_briefing"
				elif id_map.has(next_id):
					choice[1] = id_map[next_id]
				choices[choice_index] = choice
			scene["c"] = choices
			chapter_scenes[scene_index] = scene
		var chapter_start := String(chapter.get("start", chapter_scenes[0].get("id", "")))
		if campaign["start"].is_empty():
			campaign["start"] = String(id_map.get(chapter_start, chapter_scenes[0].get("id", "")))
		campaign["scenes"].append_array(chapter_scenes)
		if chapter_index + 1 < _legacy_count():
			var next_chapter := _get_legacy_story(chapter_index + 1)
			var next_scenes: Array = next_chapter.get("scenes", [])
			if not next_scenes.is_empty():
				var next_start := String(next_chapter.get("start", next_scenes[0].get("id", "")))
				var transition_id := "campaign_transition_%02d" % [chapter_index + 1]
				campaign["scenes"].append({
					"id": transition_id,
					"campaign_chapter": chapter_index + 2,
					"campaign_chapter_title": String(next_chapter.get("title", "Next Operation")),
					"set": String(next_chapter.get("setting", "jungle")),
					"objective": "Respond to the next field report and continue following the signal trail.",
					"text": "The operation is complete, but the wider emergency is not over. The field radio crackles with a new report: " + String(next_chapter.get("summary", "A new situation needs the team's help.")) + " The same unexplained signal has appeared near this location. Your team prepares for the next operation.",
					"female_line": "नई सूचना मिल गई है। पहले टीम की तैयारी जाँचते हैं, फिर अगले स्थान पर चलेंगे।",
					"male_line": "यह संकेत अलग-अलग जगहों पर दिखाई दे रहा है। हमें लोगों की मदद करते हुए इसकी सच्चाई पता करनी होगी।",
					"c": [["Accept the next operation", "chapter_%02d_%s" % [chapter_index + 2, next_start], 3]]
				})
		chapters.append({
			"title": String(chapter.get("title", "Field Operation")),
			"scene_count": chapter_scenes.size()
		})
	var operation_chapter_index := _legacy_count() + 1
	var operations_scenes: Array = [
		{
			"id": "campaign_operation_01_briefing", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "city",
			"objective": "Reach the emergency district and locate the missing rescue convoy.",
			"text": "A new emergency interrupts the field radio. A city district has gone dark after the mysterious signal appeared near its communications tower. A civilian rescue convoy is missing, and families are waiting at an evacuation point. Your Guardian remains beside you. The operations desk marks the district as the next stage of the same investigation.",
			"female_line": "पहले लोगों की सुरक्षा और निकासी का रास्ता सुनिश्चित करेंगे। फिर संकेत के स्रोत तक पहुँचेंगे।",
			"male_line": "टीम तैयार है। हमें बचाव दल को ढूँढ़ना है और इस संकेत का कारण पता करना है।",
			"c": [["Accept the emergency operation and move to the district", "campaign_operation_02_arrival", 3]]
		},
		{
			"id": "campaign_operation_02_arrival", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "city",
			"objective": "Secure a safe route for civilians before approaching the signal tower.",
			"text": "You reach the outer district. Several streets are blocked, emergency lights are still working, and frightened residents are gathering near a school shelter. A hostile patrol is watching the main road. Your first job is to open a safe route without leading civilians into danger.",
			"female_line": "भीड़ को मुख्य सड़क से दूर रखते हैं। पहले सुरक्षित गलियों का रास्ता जाँचते हैं।",
			"male_line": "मैं टीम को दो हिस्सों में बाँटकर सुरक्षित रास्ते की जाँच करूँगा।",
			"c": [["Guide residents to the marked shelter and check the side street", "campaign_operation_03_shelter", 3], ["Ask the rescue team to secure the crossing first", "campaign_operation_03_shelter", 2], ["Rush toward the tower alone", "campaign_operation_03_shelter", 1]]
		},
		{
			"id": "campaign_operation_03_shelter", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "city",
			"objective": "Rescue the people trapped inside the school shelter.",
			"text": "A caretaker reports that two families and a medic are still inside the school building. A fallen sign has jammed the side entrance. You hear someone calling from an upper room. The Guardian checks the doorway while you choose a safe way to reach them.",
			"female_line": "पहले इमारत की हालत जाँचेंगे। किसी को भी असुरक्षित सीढ़ियों पर नहीं भेजना है।",
			"male_line": "मैं अंदर फँसे लोगों से बात करूँगा और बचाव दल को सही जगह बताऊँगा।",
			"c": [["Use the clear service entrance and guide everyone out calmly", "campaign_operation_04_rescue", 3], ["Ask the medic to lead the families while you clear the entrance", "campaign_operation_04_rescue", 2], ["Try to force the damaged stairwell", "campaign_operation_04_rescue", 0]]
		},
		{
			"id": "campaign_operation_04_rescue", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "city",
			"objective": "Complete the civilian rescue and account for every person.",
			"text": "The families reach the safe zone. One older resident is missing, and the medic says the person may have gone back for a neighbour. Your Guardian's protective presence helps keep the group calm while the rescue team checks the building list.",
			"female_line": "नाम पुकारकर सबकी गिनती करेंगे। कोई पीछे छूटना नहीं चाहिए।",
			"male_line": "मैं आखिरी कमरे और निकासी सूची का मिलान करता हूँ।",
			"c": [["Check the rooms with the rescue team and confirm every name", "campaign_operation_05_patrol", 3], ["Ask the medic to recheck the shelter list", "campaign_operation_05_patrol", 2], ["Leave before the headcount is complete", "campaign_operation_05_patrol", 0]]
		},
		{
			"id": "campaign_operation_05_patrol", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "city",
			"objective": "Stop a hostile patrol from reaching the evacuation shelter.",
			"text": "A hostile patrol vehicle turns toward the shelter road. The team has cover behind a concrete barrier, and civilians are already moving away. This is a defensive operation: protect the evacuation route, avoid crossfire near the shelter, and keep the road open for the rescue convoy.",
			"female_line": "नागरिकों को सुरक्षित दूरी पर रखो। हम केवल बचाव मार्ग की रक्षा करेंगे।",
			"male_line": "कवर लेकर टीम के साथ आगे बढ़ो। किसी भी नागरिक को खतरे में नहीं डालना है।",
			"c": [["Coordinate a defensive response from cover", "campaign_operation_06_convoy", 3], ["Signal the patrol to move away while the team holds position", "campaign_operation_06_convoy", 2], ["Chase the vehicle through the crowded street", "campaign_operation_06_convoy", 0]]
		},
		{
			"id": "campaign_operation_06_convoy", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "storm",
			"objective": "Locate the missing rescue convoy and recover its emergency supplies.",
			"text": "The patrol withdraws. A radio fragment points to an underpass where the missing rescue convoy stopped. Rain is building over the city. The convoy's supplies are needed at the shelter, and the signal seems strongest near a damaged relay station.",
			"female_line": "पहले वाहन और लोगों की स्थिति पता करते हैं। बारिश से पहले सामान सुरक्षित निकालना है।",
			"male_line": "रेडियो पर संपर्क बनाए रखो। हम अंडरपास की जाँच करेंगे।",
			"c": [["Approach from the raised service road and inspect the convoy", "campaign_operation_07_relay", 3], ["Send the rescue pilot a location update and wait for support", "campaign_operation_07_relay", 2], ["Enter the flooded underpass directly", "campaign_operation_07_relay", 0]]
		},
		{
			"id": "campaign_operation_07_relay", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "city",
			"objective": "Secure the relay station and identify the source of the signal.",
			"text": "The convoy is found and its crew is safe. The relay station nearby is still active, although its control room is damaged. A repeating signal is being transmitted from a protected cabinet. You need the station engineer to isolate the power before the team can inspect it.",
			"female_line": "बिना बिजली अलग किए कैबिनेट नहीं खोलेंगे। इंजीनियर की जाँच ज़रूरी है।",
			"male_line": "मैं सुरक्षा घेरा बनाता हूँ। इंजीनियर के तैयार होने पर ही आगे बढ़ेंगे।",
			"c": [["Secure the room and let the engineer isolate the power", "campaign_operation_08_evidence", 3], ["Record the signal pattern from a safe distance", "campaign_operation_08_evidence", 2], ["Open the cabinet while it is live", "campaign_operation_08_evidence", 0]]
		},
		{
			"id": "campaign_operation_08_evidence", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "city",
			"objective": "Recover the signal record without damaging evidence.",
			"text": "The cabinet is safe. Inside is a relay log showing that the same signal has appeared near several remote settlements and jungle routes. Someone has been moving equipment between these locations. The record is incomplete, but it gives the team its next lead.",
			"female_line": "रिकॉर्ड की कॉपी बनाओ और मूल उपकरण को सुरक्षित रखो।",
			"male_line": "अब हमारे पास अगली जगह का सुराग है। इसे सुरक्षित रूप से मुख्यालय भेजते हैं।",
			"c": [["Copy the log, seal the original and report the next location", "campaign_operation_09_evacuation", 3], ["Photograph the records and leave the equipment untouched", "campaign_operation_09_evacuation", 2], ["Remove the cabinet before documenting it", "campaign_operation_09_evacuation", 0]]
		},
		{
			"id": "campaign_operation_09_evacuation", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "storm",
			"objective": "Move the rescued families and convoy crew to the safe landing zone.",
			"text": "The weather worsens. The rescue pilot reports a safe landing window near the stadium. Families, medics and the convoy crew must be moved before the road becomes unsafe. The Guardian stays with you as the team coordinates the final evacuation.",
			"female_line": "सबको समूह में लेकर सुरक्षित लैंडिंग ज़ोन तक पहुँचाओ। कोई अकेला न जाए।",
			"male_line": "मैं आखिरी वाहन की जाँच करूँगा और फिर टीम के साथ निकलूँगा।",
			"c": [["Move in organised groups and confirm the final headcount", "campaign_operation_10_debrief", 3], ["Use the rescue vehicles and keep radio contact", "campaign_operation_10_debrief", 2], ["Leave without checking the last vehicle", "campaign_operation_10_debrief", 0]]
		},
		{
			"id": "campaign_operation_10_debrief", "campaign_chapter": operation_chapter_index,
			"campaign_chapter_title": "The Signal Corridor", "set": "dawn",
			"objective": "Complete the operation report and prepare for the next signal location.",
			"text": "The evacuation is complete. The convoy supplies reach the shelter, the missing people are safe, and the relay log is secured. The operation has revealed that the signal is part of a much wider network. A new location appears on the operations map. This was one rescue, not the end of the journey.",
			"female_line": "सभी लोग सुरक्षित हैं। अब अगली सूचना के लिए टीम और सामान तैयार रखते हैं।",
			"male_line": "हमने लोगों को बचा लिया, लेकिन संकेत का पूरा रहस्य अभी बाकी है। अगला अभियान शुरू होगा।",
			"c": [["Complete the operation and continue the main campaign", "END", 3]]
		}
	]
	campaign["scenes"].append_array(operations_scenes)
	chapters.append({
		"title": "The Signal Corridor",
		"scene_count": operations_scenes.size()
	})
	campaign["chapters"] = chapters
	campaign["target_seconds"] = 0.0
	return campaign


static func get_story(_index: int = 0) -> Dictionary:
	return _build_main_campaign()


static func get_all() -> Array:
	return [_build_main_campaign()]
