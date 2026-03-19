'data' DIRECTORY FILES DESCRIPTION


1. BERT_annotations.zip:
Archive structure:
	BERT_annotations/
		<movie_0_name>_<movie_0_imdb_id>_anno.txt
		<movie_1_name>_<movie_1_imdb_id>_anno.txt
		...

Data description:
	Each TXT-file consists of rows of the following type:
	<label>: <data>
	where <label> can be 'dialog', 'scene_heading', 'speaker_heading' or 'text', <data> - text row from original screenplay
	

2. manual_annotations.zip:
Archive structure:
	manual_annotations/
		<movie_0_name>_<movie_0_imdb_id>_manual_anno.txt
		<movie_1_name>_<movie_1_imdb_id>_manual_anno.txt
		...

Data description:
	Each TXT-file consists of rows with one of the following types (or empty row):
	1) <label>: <data>
	2) <data>
	where <label> can be 'dialog', 'scene_heading', 'speaker_heading' or 'text', <data> - text row from original script. <data> from 2) refers to the last mentioned <label>


3. raw_text_lemmas.zip:
Archive structure:
	raw_text_lemmas/
		<movie_0_name>_<movie_0_imdb_id>_lemmas.txt
		<movie_1_name>_<movie_1_imdb_id>_lemmas.txt
		...

Data description:
	Each TXT-file consists of words lemmas and punctuation from original text splited by space

4. raw_texts.zip:
Archive structure:
	raw_texts/
		<movie_0_name>_<movie_0_imdb_id>.txt
		<movie_1_name>_<movie_1_imdb_id>.txt
		...

Data description:
	Each TXT-file consists of text rows from original screenplay


5. rule_based_annotations.zip:
Archive structure:
	rule_based_annotations/
		<movie_0_name>_<movie_0_imdb_id>.json
		<movie_1_name>_<movie_1_imdb_id>.json
		...

Data description:
	Each JSON-file has data of following type:
	root: []
		0: []
			0: {}
				<data_dict>
			1: {}
				<data_dict>
			...
		1: []
			0: {}
				<data_dict>
			1: {}
				<data_dict>
			...
		...

	where <data_dict> can be one of following type (dict values filled with example data): 

	1)  {
            "head_type": "heading", 
            "head_text": {
                "subj": null, 
                "location": null, 
                "terior": null, 
                "ToD": null, 
                "shot type": null
            }, 
            "text": "He shakes a TAMBOURINE at the mike and one of his sudden  giant Indian YELLS rock through the studio."
        }
	2)  {
            "head_type": "speaker/title", 
            "head_text": {
                "speaker/title": "JIM"
            }, 
            "text": "WAKE UP!!!! HAS THIS DREAM STOPPED!!!!"
        }
	3)
	   {
            "head_type": "transition", 
            "head_text": {
                "transition": "DISSOLVING TO:"
            }, 
            "text": ""
        }
			
	More information here: https://github.com/drwiner/ScreenPy