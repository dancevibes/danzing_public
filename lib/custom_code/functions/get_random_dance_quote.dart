import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import '/flutter_flow/custom_functions.dart';
import '/flutter_flow/lat_lng.dart';
import '/flutter_flow/place.dart';
import '/flutter_flow/uploaded_file.dart';
import '/backend/backend.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '/backend/schema/structs/index.dart';
import '/auth/firebase_auth/auth_util.dart';

String? getRandomDanceQuote() {
  final List<Map<String, String>> quotes = [
    {
      "quote":
          "First, learn all the good from the past, watch the bad carefully, and throw it out.",
      "dancer": "Dame Ninette de Valois"
    },
    {
      "quote":
          "The smile is the dance of the face - the dance is the smile of the limbs.",
      "dancer": "Dame Ninette de Valois"
    },
    {
      "quote":
          "What is art? It is not just nature, it is nurtured nature. It is intelligence applied to what physical ability you have.",
      "dancer": "Rudolph Nureyev"
    },
    {"quote": "The only critic is a full house.", "dancer": "Rudolph Nureyev"},
    {
      "quote":
          "Great artists express their true selves; pretension leads to mediocrity in both art and life.",
      "dancer": "Dame Margot Fonteyn"
    },
    {
      "quote":
          "The key is taking work seriously, not oneself\u2014doing the first is vital; the second is disastrous.",
      "dancer": "Dame Margot Fonteyn"
    },
    {
      "quote":
          "I've learned to be myself; all great artists must, but it takes a very long time.",
      "dancer": "Dame Margot Fonteyn"
    },
    {
      "quote":
          "Why hold back? What are you saving for? There is no other time\u2014only now. Right now.",
      "dancer": "George Balanchine"
    },
    {
      "quote": "Music must be seen, and dance must be heard.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "When young, you can do anything without judgment, just like hungry teens. Later, you gain clarity through analysis.",
      "dancer": "Sylvie Guillem"
    },
    {
      "quote":
          "No one person can change the world, but one and one and one add up.",
      "dancer": "Sylvie Guillem"
    },
    {
      "quote":
          "Be good to yourself, others, and everything you do. Live well\u2014be interesting and interested. Don\u2019t waste time.",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote":
          "I really reject that kind of comparison that says, Oh, he is the best. This is the second best. There is no such thing.",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote":
          "To follow, without halt, one aim: that's the secret of success.",
      "dancer": "Anna Pavlova"
    },
    {
      "quote":
          "Within us all is a hidden beauty that drives us to dance, expressing and growing our instinct for grace.",
      "dancer": "Anna Pavlova"
    },
    {
      "quote":
          "Rhythm is a fundamental fact of life, the key, indeed, to the universe.",
      "dancer": "Anna Pavlova"
    },
    {
      "quote":
          "Of all the wonders that the world had to offer, only art promised immortality.",
      "dancer": "Sergei Diaghilev"
    },
    {
      "quote":
          "The finest inheritance you can give to a child is to allow it to make its own way, completely on its own feet.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote":
          "Most people waste 25\u201330 years before breaking through the actual and conventional lies around them.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote": "You were once wild here. Don't let them tame you.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote":
          "I have come to the conclusion that it is better to be silent than to speak.",
      "dancer": "Vaslav Nijinsky"
    },
    {
      "quote": "I am not crying, but have tears in my heart.",
      "dancer": "Vaslav Nijinsky"
    },
    {
      "quote":
          "Dancing is creating a sculpture that is visible only for a moment.",
      "dancer": "Erol Ozan"
    },
    {
      "quote":
          "I knew that I just didn't have it in me to give up, even if I sometimes felt like a fool for continuing to believe.",
      "dancer": "Misty Copeland"
    },
    {
      "quote":
          "Ballet is a collaboration; even solos borrow everyone's attention before passing it on to the next dancer.",
      "dancer": "Anne-Sophie Jouhanneau"
    },
    {
      "quote":
          "Ballet is about harmony. And harmony can only be achieved in the spirit of teamwork.",
      "dancer": "Anne-Sophie Jouhanneau"
    },
    {
      "quote": "I have locked my heart away in a pink satin slipper.",
      "dancer": "Edgar Degas"
    },
    {
      "quote":
          "Dancing is a language without words, where every movement tells a story beyond just steps.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "Ballet is the only place where you can be a princess and a warrior at the same time.",
      "dancer": "Unknown"
    },
    {
      "quote": "A ballerina is a sculpture that is only visible for a moment.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "The mirror is not your enemy. It is your best friend. It shows you what you need to fix.",
      "dancer": "Unknown"
    },
    {
      "quote": "Turn your pain into power and your sweat into gold.",
      "dancer": "Unknown"
    },
    {"quote": "Movement never lies.", "dancer": "Martha Graham"},
    {
      "quote":
          "We learn by practice\u2014whether dancing or living, the principle remains the same.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "There is a life force in you, expressed uniquely through your actions\u2014one of a kind in all time.",
      "dancer": "Martha Graham"
    },
    {
      "quote": "Dance is a song of the body. Either of joy or pain.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Dancing is discovery\u2014how the ankle bone relates to the floor for a perfect stance.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Dance is for everybody; it comes from the people and should always be given back to them.",
      "dancer": "Alvin Ailey"
    },
    {
      "quote":
          "Making dances is an act of progress, growth, music, teaching, celebration, and joy.",
      "dancer": "Alvin Ailey"
    },
    {
      "quote":
          "I wanted to explore black culture, and I wanted that culture to be a revelation.",
      "dancer": "Alvin Ailey"
    },
    {
      "quote":
          "To be who you are and become what you are capable of is the only goal worth living.",
      "dancer": "Alvin Ailey"
    },
    {
      "quote":
          "My dancers must do anything, no matter their color\u2014I want to show the world we are all human beings.",
      "dancer": "Alvin Ailey"
    },
    {"quote": "Hard times require furious dancing.", "dancer": "Alice Walker"},
    {
      "quote": "Everything in dancing is style, allusion, the essence of man.",
      "dancer": "Alvin Ailey"
    },
    {
      "quote":
          "You must love dancing to keep at it\u2014no manuscripts, no paintings, just the dance itself.",
      "dancer": "Merce Cunningham"
    },
    {
      "quote": "The only way to do it is to do it.",
      "dancer": "Merce Cunningham"
    },
    {
      "quote":
          "Dance is an art in space and time. The object of the dancer is to obliterate that.",
      "dancer": "Merce Cunningham"
    },
    {
      "quote":
          "Movement is expressive. It is not a means to an end, it is the end itself.",
      "dancer": "Merce Cunningham"
    },
    {
      "quote":
          "I don't want people who want to dance, I want people who have to dance.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "Dance is the only art of which we ourselves are the stuff of which it is made.",
      "dancer": "Ted Shawn"
    },
    {
      "quote":
          "I believe dance is the oldest, noblest, and most complete of all the arts.",
      "dancer": "Ted Shawn"
    },
    {
      "quote": "Dance is the hidden language of the soul.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "I'm not interested in how people move; I'm interested in what makes them move.",
      "dancer": "Pina Bausch"
    },
    {"quote": "Dance, dance, otherwise we are lost.", "dancer": "Pina Bausch"},
    {
      "quote": "Everything must come from the heart, must be lived.",
      "dancer": "Pina Bausch"
    },
    {
      "quote": "Art is the only way to run away without leaving home.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "Creativity is a habit, and the best creativity is the result of good work habits.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote": "Dance expresses joy better than anything else.",
      "dancer": "Bob Fosse"
    },
    {
      "quote":
          "Sing when emotions overflow beyond words; dance when feelings grow too strong to contain.",
      "dancer": "Bob Fosse"
    },
    {"quote": "Choreography is writing on your feet.", "dancer": "Bob Fosse"},
    {
      "quote": "Don't dance for the audience, dance for yourself.",
      "dancer": "Bob Fosse"
    },
    {
      "quote":
          "Every movement, every step, every gesture should come from a place of honesty.",
      "dancer": "Bob Fosse"
    },
    {
      "quote":
          "I don't have a message to give to the world. I just want to dance.",
      "dancer": "Fred Astaire"
    },
    {
      "quote": "Do it big, do it right, and do it with style.",
      "dancer": "Fred Astaire"
    },
    {
      "quote":
          "Some people seem to think that good dancers are born, but all the good dancers I have known are taught or self-taught.",
      "dancer": "Fred Astaire"
    },
    {
      "quote":
          "I don\u2019t dance to prove or express anything\u2014I just dance.",
      "dancer": "Fred Astaire"
    },
    {
      "quote": "You dance love, and you dance joy, and you dance dreams.",
      "dancer": "Gene Kelly"
    },
    {
      "quote":
          "If Fred Astaire is the Cary Grant of dance, I'm the Marlon Brando.",
      "dancer": "Gene Kelly"
    },
    {
      "quote":
          "I didn't want to be a dancer. I wanted to be a shortstop for the Pittsburgh Pirates.",
      "dancer": "Gene Kelly"
    },
    {
      "quote":
          "I don't remember not dancing. When I knew I was alive with my parents, able to walk and talk, I could dance.",
      "dancer": "Gregory Hines"
    },
    {"quote": "If you have tap shoes, you're in.", "dancer": "Gregory Hines"},
    {
      "quote":
          "Tap dancing is a conversation between my feet and music, a constantly evolving, changing dialogue.",
      "dancer": "Savion Glover"
    },
    {
      "quote":
          "I grew up watching Gregory Hines banging out rhythms like drum beats, and Jimmy Slyde dancing these melodies.",
      "dancer": "Savion Glover"
    },
    {
      "quote":
          "Hip hop is a way of life. It's the way you talk, the way you walk, the way you dress, and the way you dance.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "Whatever you're curious about, dive into it, understand it, and then rip it apart.",
      "dancer": "Parris Goebel"
    },
    {
      "quote":
          "I want to create something unseen that makes people feel something new.",
      "dancer": "Parris Goebel"
    },
    {
      "quote":
          "Flamenco is not just a dance; it's a way of life, a way of expressing the deepest emotions of the human soul.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "In Indian classical dance, every gesture has a meaning, every movement is a prayer.",
      "dancer": "Unknown"
    },
    {
      "quote": "Dance is the hidden language of the soul of the people.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "To dance is to be out of yourself. Larger, more beautiful, more powerful.",
      "dancer": "Agnes de Mille"
    },
    {
      "quote":
          "The truest expression of a people is in its dance and its music. Bodies never lie.",
      "dancer": "Agnes de Mille"
    },
    {
      "quote":
          "Dancing is the loftiest and most beautiful art, not a translation of life\u2014it is life itself.",
      "dancer": "Havelock Ellis"
    },
    {
      "quote":
          "Dance is like life. It exists as you are flitting through it, and when it's over, it's done.",
      "dancer": "Jerome Robbins"
    },
    {
      "quote":
          "To be a great dancer, one must be willing to dig deep and find their true passion.",
      "dancer": "Jerome Robbins"
    },
    {
      "quote":
          "I'll come as anything you want. I can perform. I can choreograph.",
      "dancer": "Jerome Robbins"
    },
    {
      "quote": "If you dance with your heart, your body will follow.",
      "dancer": "Mia Michaels"
    },
    {
      "quote":
          "Stay hungry to be your best. Never settle\u2014there's always room to grow and improve your artistry.",
      "dancer": "Mia Michaels"
    },
    {
      "quote": "The beauty of art is that there are no rules.",
      "dancer": "Mia Michaels"
    },
    {
      "quote":
          "I will always dance in my spirit and I will dance through dancers' bodies because those are my instruments.",
      "dancer": "Mia Michaels"
    },
    {"quote": "Dancers are the athletes of God.", "dancer": "Albert Einstein"},
    {
      "quote":
          "Dance is your heartbeat and breath\u2014the rhythm of life, expressing joy, sadness, and every emotion in time.",
      "dancer": "Jacques d'Amboise"
    },
    {
      "quote":
          "To dance is to be larger, more beautiful, more powerful\u2014glory on earth, yours for the taking.",
      "dancer": "Agnes de Mille"
    },
    {
      "quote":
          "Choreography is the art of making a dance. It is the art of creating a language of movement.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "A dance teacher helps their students find the song in their heart, the beat in their feet, and a passion for life.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "Teaching dance is not just about steps; it's about teaching life lessons through movement.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "The best dance teachers are those who show you where to look but don't tell you what to see.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "Dance is the only art where the artist is the canvas and the paint.",
      "dancer": "Unknown"
    },
    {
      "quote":
          "Every child is a dancer. The problem is how to remain a dancer once we grow up.",
      "dancer": "Unknown"
    },
    {
      "quote": "Dance is a conversation between body and soul.",
      "dancer": "Unknown"
    },
    {
      "quote": "The job of the choreographer is to make the music visible.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "God creates, I do not create. I assemble and I steal, everywhere to do it.",
      "dancer": "George Balanchine"
    },
    {"quote": "Ballet is woman.", "dancer": "George Balanchine"},
    {
      "quote": "Dancers are instruments, like a piano the choreographer plays.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "In my ballets, woman is first. Men are attendants. Flowers are also beautiful, but women are more beautiful.",
      "dancer": "George Balanchine"
    },
    {
      "quote": "There are no mothers-in-law in ballet.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "A brand-new pair of toe shoes presents itself to us as an enemy with a will of its own that must be tamed.",
      "dancer": "Toni Bentley"
    },
    {
      "quote":
          "A child sings before it speaks, dances almost before it walks. Music is in our hearts from the beginning.",
      "dancer": "Pamela Brown"
    },
    {
      "quote":
          "A creative person must create\u2014anything\u2014from dancing to building cactus gardens; creativity must continue.",
      "dancer": "Katherine Dunham"
    },
    {
      "quote": "A dance is a measured pace, as a verse is a measured speech.",
      "dancer": "Francis Bacon"
    },
    {
      "quote": "A dance legacy must be performed in order to be preserved.",
      "dancer": "Ann Daly"
    },
    {
      "quote":
          "A dance performance is like a battlefield; you must hold the attention of thousands, many who don't know your language.",
      "dancer": "Yamini Krishnamurthy"
    },
    {
      "quote":
          "A dancer dies twice: first when their trained body no longer obeys. I changed steps, but I only wanted to dance.",
      "dancer": "Martha Graham"
    },
    {
      "quote": "A day I don\u2019t dance is a day I don\u2019t live.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Many insisted on a wall between modern dance and ballet, but I think walls are very unhealthy.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "Turn up the music, close your eyes, and let the music take over your soul.",
      "dancer": "Ramsay Burt"
    },
    {
      "quote":
          "A pas de deux is a dialogue of love. How can there be conversation if one partner is dumb?",
      "dancer": "Rudolf Nureyev"
    },
    {
      "quote": "A real ballerina must fill her space with her own personality.",
      "dancer": "Natalia Makarova"
    },
    {
      "quote": "A star danced, and under that was I born.",
      "dancer": "William Shakespeare"
    },
    {
      "quote":
          "A toe shoe is an eccentric as the ballerina who wears it: their marriage is a commitment.",
      "dancer": "Toni Bentley"
    },
    {
      "quote": "A weak first step transmits nothing.",
      "dancer": "Mai Kishikawa"
    },
    {
      "quote":
          "After I stopped dancing, I was unable to listen to beautiful music.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "All dance is expression. Without it, it's just the circus. Dancers must express and project.",
      "dancer": "Luis Fuente"
    },
    {"quote": "All that music and only two feet.", "dancer": "Source Unknown"},
    {
      "quote":
          "Children's gestures are graceful; distortion begins with the dancing master's teachings.",
      "dancer": "Sir Joshua Reynolds"
    },
    {
      "quote":
          "Though dance is silent, we must say what we mean; expressing it makes us scream louder when we dance.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "Art is an invented process, requiring discipline and control to unite mind, body, and spirit into natural flow.",
      "dancer": "Merce Cunningham"
    },
    {
      "quote":
          "And when they ask you, \u2018what is your church?\u2019 you say, \u2018I dance.",
      "dancer": "Source Unknown"
    },
    {"quote": "Dance all night, sleep all day.", "dancer": "Anna Pavlova"},
    {
      "quote": "Any problem in the world can be solved by dancing.",
      "dancer": "James Brown"
    },
    {
      "quote":
          "Anyone who says sunshine brings happiness has never danced in the rain.",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Art is not what you see, but what you make others see.",
      "dancer": "Edgar Degas"
    },
    {
      "quote": "As soon as I hear music, something in me starts to vibrate.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "As the sun rose, they clasped hands and danced sensuously, moving as one, their faces glowing with joy.",
      "dancer": "Hannah Fielding"
    },
    {
      "quote": "Ballet dancers always have a POINTE!",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Ballet demands intense physical training like Olympians, aiming for perfection to express the pure nature of the art.",
      "dancer": "George Balanchine"
    },
    {
      "quote": "Ballet is a dance executed by the human soul.",
      "dancer": "Alexander Pushkin"
    },
    {
      "quote":
          "Ballet is important and significant \u2013 yes.\u00a0 But first of all, it is a pleasure.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "Ballet isn\u2019t just movement or abstract; it\u2019s beautiful, with moments that make me want to cry.",
      "dancer": "Nina Ananiashvili"
    },
    {
      "quote": "And if the music is good, you dance.",
      "dancer": "George Borodin"
    },
    {
      "quote": "Ballet is only good when it is great.",
      "dancer": "Arlene Croce"
    },
    {
      "quote":
          "Ballet is the one form of theater where nobody speaks a foolish word all evening, nobody on the stage at least.",
      "dancer": "Edwin Denby"
    },
    {
      "quote":
          "Ballet technique is arbitrary and very difficult. It never becomes easy; it becomes possible.",
      "dancer": "Agnes De Mille"
    },
    {
      "quote":
          "Basic dance focuses on motion as its own end, unlike basketball where motion serves a purpose beyond itself.",
      "dancer": "Alwin Nikolais"
    },
    {
      "quote":
          "Face the unknown, seek guidance, and blend talent with art\u2019s history to truly reach your full potential.",
      "dancer": "Edward Villella"
    },
    {"quote": "Be in it. Get drunk in the moment.", "dancer": "Alonzo King"},
    {
      "quote":
          "Be like a tree branch; flex to face sorrow\u2019s wind, flex harder to dance in happiness\u2019s breeze.",
      "dancer": "Santosh Kalwar"
    },
    {
      "quote":
          "Beginners take intermediate classes; intermediates take advanced classes; advanced dancers take private lessons.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Birds use their wings to fly, because they do not know how to dance.",
      "dancer": "Zeynep Okcu"
    },
    {"quote": "Bleeding feet will bond us.", "dancer": "Liza Minelli"},
    {
      "quote":
          "Choreography is simpler than you think. Just do it, don\u2019t overthink, and make something interesting.",
      "dancer": "George Balanchine"
    },
    {"quote": "My kitchen is for dancing.", "dancer": "Harriet Cavalli"},
    {"quote": "Dance first, think later.", "dancer": "William James"},
    {
      "quote": "Darling, don't ever be too shy to dance your heart out.",
      "dancer": "Author Unknown"
    },
    {"quote": "Go where the people dance.", "dancer": "Michael Jackson"},
    {
      "quote":
          "Creativity is allowing oneself to make mistakes.\u00a0 Art is knowing which ones to keep.",
      "dancer": "Scott Adams"
    },
    {"quote": "Shake it off.", "dancer": "Debbie Dee"},
    {
      "quote": "Dance can give the inarticulate a voice.",
      "dancer": "Pamela Brown"
    },
    {
      "quote": "Dance every performance as if it were your last.",
      "dancer": "Erik Bruhn"
    },
    {
      "quote": "Dance first. Think later.\u00a0 It\u2019s the natural order.",
      "dancer": "Samuel Beckett"
    },
    {
      "quote":
          "Dance for yourself. If others understand, great. If not, keep doing what interests you until it no longer does.",
      "dancer": "Louis Horst"
    },
    {
      "quote":
          "Dance from your heart and love your music, and the audience will love you in return.",
      "dancer": "Maria Tallchief"
    },
    {
      "quote":
          "Dance unfolds like a tree giving leaves, flowers, and fruit\u2014nothing so beautiful is done in haste. Pt.",
      "dancer": "Birju Maharaj"
    },
    {
      "quote":
          "Dance lets us dream bigger and feel our connectedness; with closed eyes, we are all brothers.",
      "dancer": "Russell Clark"
    },
    {
      "quote":
          "Dance is fleeting; ballets fade, dancers retire, creators pass, and only memories of glory stay.",
      "dancer": "Jack Anderson"
    },
    {
      "quote":
          "Dance is a body of feeling lived beyond words\u2014felt first, reasoned never, existing on a primordial, sentient level.",
      "dancer": "Sondra Horton Fraleigh"
    },
    {
      "quote": "Dance is a delicate balance between perfection and beauty.",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Dance is a little insanity that does us all a lot of good.",
      "dancer": "Edward Demby"
    },
    {
      "quote": "Dance is a song of the body.\u00a0 Either of joy or pain.",
      "dancer": "Martha Graham"
    },
    {
      "quote": "Dance is an art, paint your dream and follow it.",
      "dancer": "Steven Thompson"
    },
    {
      "quote":
          "Dance is bigger than the body; it extends beyond your fingers\u2014it's your dancing spirit shining beyond limits.",
      "dancer": "Judith Jamison"
    },
    {
      "quote":
          "Dance is for everybody; it comes from the people and should always be shared with them.",
      "dancer": "Alvin Ailey"
    },
    {
      "quote":
          "Dance is joy.\u00a0 Dance s love.\u00a0 Dance is what dreams are made of.",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Dance is life, the rest is just rehearsal!",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Dance is like wine it matures with every performance.",
      "dancer": "Alarmel Valli"
    },
    {"quote": "Dance is music made visible.", "dancer": "George Balanchine"},
    {
      "quote":
          "Dance is so important in the world, it needs no language.\u00a0 Our bodies speak a language of its own.",
      "dancer": "Ibrahim Farrah"
    },
    {
      "quote":
          "Dance is the art form; the body is the instrument.\u00a0 Learn to play the instrument so you can master the art form.",
      "dancer": "Debbie Dee"
    },
    {
      "quote":
          "Dance is the loftiest, most moving art, not a translation of life\u2014it is life itself!",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Dance is the movement of the universe concentrated in an individual.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote":
          "Dance is the only art in which we ourselves are the stuff of which it is made.",
      "dancer": "Ted Shawn"
    },
    {"quote": "Dance is the song of the body.", "dancer": "Martha Graham"},
    {
      "quote":
          "Dance isn\u2019t just about fancy footwork.\u00a0 It requires grace, discipline, and major muscles.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Dance isn\u2019t something that can be explained in words.\u00a0 It has to be danced.",
      "dancer": "Paige Arden"
    },
    {"quote": "Dance to express, not to impress.", "dancer": "Source Unknown"},
    {
      "quote": "Dance, even if you have nowhere to do it but your living room.",
      "dancer": "Kurt Vonnegut"
    },
    {
      "quote":
          "Dance, in its broadest sense, is a physical acknowledgment of the rhythm of the universe and of our own lives.",
      "dancer": "Carol Roan"
    },
    {
      "quote":
          "Dance, one of the oldest forms of artistic expression, requires only the human body for its realization.",
      "dancer": "Igor Youskevitch"
    },
    {"quote": "Dancers always win!", "dancer": "Source Unknown"},
    {
      "quote":
          "Dancers truly want to dance, no need to beg. But they build walls, as dancing is a constant, personal confession.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "Dancers are among the most passionate and dedicated of artists and rarely take their work for granted.",
      "dancer": "Source Unknown"
    },
    {"quote": "Dancers are athletes of God.", "dancer": "Albert Einstein"},
    {
      "quote": "Dancers are the messengers of the gods.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Dancers turn ugly, callused, blistered feet into something seen as the most beautiful things on Earth.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Dancers offer us our only earthly chance to catch a glimpse of the angelic host.",
      "dancer": "Source Unknown"
    },
    {"quote": "Dancers turn out better!", "dancer": "Source Unknown"},
    {
      "quote":
          "Dancing lets me explore myself, learn my limits and strengths, face adversity, and discover what I\u2019m made of.",
      "dancer": "Andrew Asnes"
    },
    {
      "quote":
          "Dancing seems glamorous and easy, but the path is hard\u2014fatigue, frustration, and daily small deaths.",
      "dancer": "Martha Graham"
    },
    {
      "quote": "Dancing can reveal all the mystery that music conceals.",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote":
          "Dancing faces you towards Heaven, whichever direction you turn.",
      "dancer": "Terri Guillemets"
    },
    {
      "quote":
          "Dancing gets on your brain and makes you crazy, but it\u2019s a good crazy, like love.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Dancing in all forms\u2014feet, ideas, words, and pen\u2014must be part of all noble education.",
      "dancer": "Friedrich Nietzsche"
    },
    {"quote": "Dancing is a sweat job.", "dancer": "Fred Astaire"},
    {
      "quote":
          "Dancing is a living art of the moment; once done, only memories and pictures remain of the dancer\u2019s craft.",
      "dancer": "Martha Graham"
    },
    {
      "quote": "Dancing is just discovery, discovery, discovery.",
      "dancer": "Martha Graham"
    },
    {
      "quote": "Dancing is like bank robbery, it takes split-second timing.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "Dancing is like breathing \u2013 missing a day doing either is very bad.",
      "dancer": "Vera Ellen"
    },
    {
      "quote":
          "Dancing is like life:\u00a0 it\u2019s good to have a plan, but be prepared to improvise.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Dancing is moving to the music without stepping on anyone\u2019s toes, pretty much the same as life.",
      "dancer": "Robert Brault"
    },
    {
      "quote": "Dancing is poetry with arms and legs.",
      "dancer": "Charles Baudelaire"
    },
    {
      "quote":
          "Dance is the purest expression, living in space and time, where artist and creation become one.",
      "dancer": "Lyall Watson"
    },
    {
      "quote":
          "Dancing is the art of getting your feet out of the way faster than your partner can step on them.",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Dancing is the hidden language of the soul.",
      "dancer": "Martha Graham"
    },
    {"quote": "Dancing is the poetry of the foot.", "dancer": "John Dryden"},
    {
      "quote": "Dancing is the world\u2019s favorite metaphor.",
      "dancer": "Kristy Nilsson"
    },
    {
      "quote":
          "Dancing trains girls to anticipate a man's moves before he makes them.",
      "dancer": "Christopher Morley"
    },
    {
      "quote":
          "Dancing should seem effortless, like an optical illusion. After hard moves, you bow as if saying, \"It was nothing.",
      "dancer": "Bruce Marks"
    },
    {
      "quote":
          "Dancing with the feet is one thing, but dancing with the heart is another.",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Dancing: The highest intelligence in the freest body.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote":
          "Dancing\u2019s just a conversation between two people.\u00a0 Talk to me.",
      "dancer": "Steven Rogers"
    },
    {
      "quote":
          "Do not brood. It makes the moment you are living in unavailable for learning and life.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote": "Don\u2019t dance for the audience; dance for yourself.",
      "dancer": "Bob Fosse"
    },
    {
      "quote":
          "Don\u2019t judge me until you\u2019ve taken a walk in my pointe shoes.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Don\u2019t expect to dance forever; plan for when your ability to leap or turn lessens and start thinking differently.",
      "dancer": "Katherine Dunham"
    },
    {
      "quote":
          "Swordplay is like dance\u2014a logical, sophisticated step, but in fights, one must take the unexpected step.",
      "dancer": "Lisa Tawn Bergren"
    },
    {"quote": "Eat, sleep, breathe\u2026dance!", "dancer": "Source Unknown"},
    {
      "quote":
          "Even without a perfect body, you can make a hand speak in many different ways\u2014everyone has that power.",
      "dancer": "Sarah Lamb"
    },
    {"quote": "Even the ears must dance.", "dancer": "Natalie Makarova"},
    {
      "quote":
          "Even as a pro, I never know how I'll dance a moment I haven't lived\u2014feeling both insecure and excited.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "In rehearsal or performance, I give my all\u2014glowing in the dark, reaching out so the audience feels me.",
      "dancer": "Mitzi Gaynor"
    },
    {
      "quote": "Even when she walks one would believe that she dances.",
      "dancer": "Charles Baudelaire"
    },
    {
      "quote":
          "Every day brings a chance for you to draw in a breath kick off your shoes, and dance.",
      "dancer": "Oprah Winfrey"
    },
    {
      "quote":
          "Everyday has a surprise \u2013 wonder what today\u2019s will be? I am ready to unwrap it!",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Everyday there must be something I can\u2019t do, otherwise it\u2019s boring.",
      "dancer": "Maret Robier"
    },
    {
      "quote": "Fantasy is a reality you can dance to.",
      "dancer": "Richard Cohen"
    },
    {
      "quote": "Ferocity doesn\u2019t care what it looks like.",
      "dancer": "Maurya Kerr"
    },
    {
      "quote":
          "Fifth positions, energy, musicality\u2014not just technique. To stand out, be yourself and reveal your spirit.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "Fine dancing, like virtue, must be its own reward; onlookers are usually thinking of something else.",
      "dancer": "Jane Austen"
    },
    {
      "quote":
          "\u201cFirst comes the sweat.\u00a0 Then comes the beauty if you\u2019re very lucky and have said your prayers.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "Follow your passion. Work hard at what drives you\u2014nothing comes without effort.",
      "dancer": "Tomas Schramek"
    },
    {
      "quote":
          "Football isn\u2019t a contact sport; it\u2019s a collision sport.\u00a0 Dancing is a contact sport.",
      "dancer": "Vince Lombardi"
    },
    {
      "quote": "Football players call it training; Dancers call it routine!",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Football players practice, dancers work!",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "For I have trained myself and am training myself always to be able to dance lightly in the service of thought.",
      "dancer": "Johannes Climacus"
    },
    {
      "quote":
          "God creates; I assemble and steal from what I see, from dancers, and from others to create.",
      "dancer": "George Balanchine"
    },
    {
      "quote": "God respects us when we work, but he loves us when we dance.",
      "dancer": "Les Blanc"
    },
    {
      "quote": "Grace is to the body as judgement is to the mind.",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Great art is never perfect; perfect art is never great.",
      "dancer": "Edward Abbey"
    },
    {
      "quote":
          "Great artists express themselves truly; pretension leads to mediocrity in both art and life.",
      "dancer": "Margot Fonteyn"
    },
    {
      "quote":
          "Great dancers are not great because of their technique, they are great because of their passion.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Gene Kelly said dancing was a man\u2019s game, as much a sport as baseball\u2014and he made all of America believe it.",
      "dancer": "Liza Minnelli"
    },
    {
      "quote":
          "He remembers his solo in his mind but can't recreate the onstage moment\u2014where he danced free, blind, and deaf to it all.",
      "dancer": "Evan Fallenberg"
    },
    {
      "quote":
          "He was shockingly easy to follow\u2014every move like reading his mind. Their dance was a perfect, thrilling match.",
      "dancer": "Heather Dixon"
    },
    {
      "quote": "He who dances without leading is merely making the girl mad.",
      "dancer": "Author Unknown"
    },
    {
      "quote":
          "Hold your hands out gently. See each person's unique beauty. Use it when you dance. Respect your individuality.",
      "dancer": "Artemis Mourat"
    },
    {
      "quote":
          "Hold yourself responsible for a higher standard than anyone else expects of you.",
      "dancer": "Source Unknown"
    },
    {
      "quote": "How can we know the dancer from the dance?",
      "dancer": "William Butler Yeats"
    },
    {
      "quote":
          "How did she do it? Dancing with Q., I understood\u2014pain sleeps briefly, and joy wakes it again.",
      "dancer": "Lynn Sharon Schwartz"
    },
    {
      "quote": "I am a cloud \u2013 in trousers.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "I am a dancer. We learn by practice\u2014dancing or living\u2014performing acts that shape achievement and spirit.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Movement is a life law, our energy flow and behavior. Moving your way brings surprise, delight, anxiety\u2014no judgments ...",
      "dancer": "Mary Whitehouse"
    },
    {
      "quote":
          "I'm an actress first, dancer second\u2014the actor gives the dancer a reason to move. Then I developed my singing voice.",
      "dancer": "Liza Minnelli"
    },
    {
      "quote":
          "You can't create ballet by frowning and forcing it; aiming for a masterpiece can stop it from ever finishing.",
      "dancer": "George Balanchine"
    },
    {"quote": "I dance, therefore I am.", "dancer": "Source Unknown"},
    {
      "quote": "I do everything I know how in a dance.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "I do everything the man does, only backwards and in high heels!",
      "dancer": "Ginger Rogers"
    },
    {
      "quote":
          "I do not know what the spirit of a philosopher could more wish to be than a good dancer.\u00a0 For the dance is his ideal.",
      "dancer": "Friedrich Wilhelm Nietzsche"
    },
    {
      "quote":
          "I do not try to dance better than anyone else.\u00a0 I only try to dance better than myself.",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote": "I don\u2019t want life to imitate art. I want life to be art.",
      "dancer": "Carrie Fisher"
    },
    {
      "quote":
          "I don\u2019t want people who want to dance, I want people who have to dance.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "I don\u2019t want to hide.\u00a0 I want to slow dance with you again.\u00a0 I want to dance with you forever.",
      "dancer": "Sarah Black"
    },
    {
      "quote":
          "Dance is the expression of the soul; I hope every dance reveals something of myself or human beauty.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Dance keeps depression away; when you dance, troubles fade. It\u2019s the best joyful way to care for your health.",
      "dancer": "Patrick Swayze"
    },
    {
      "quote":
          "In the studio, I bring the choreographer\u2019s mind to life\u2014sometimes you have the idea, sometimes you are it.",
      "dancer": "Angel Corella"
    },
    {
      "quote":
          "Slower is faster. With daily, patient practice and purpose, you\u2019ll gain the energy, confidence, and timing to soar.",
      "dancer": "Edward Villella"
    },
    {
      "quote":
          "I have a fabulous life.\u00a0 It is interesting and rigorous.\u00a0 I work hard.\u00a0 So leave me alone.\u00a0 Watch my dust.\u00a0 Shut up.",
      "dancer": "Mark Morris"
    },
    {
      "quote":
          "On stage, I give all\u2014legs, feet, body\u2014to tell a story, sometimes crying or loving when I feel it.",
      "dancer": "Sylvie Gulliem"
    },
    {
      "quote":
          "I knew stagecraft and strength to lift partners softly, but eye contact is key to staying connected and in character.",
      "dancer": "James Mitchell"
    },
    {
      "quote":
          "I learned to act by watching Martha Graham dance, and I learned to dance by watching Charlie Chaplin act.",
      "dancer": "Louise Brooks"
    },
    {
      "quote":
          "I like Indian girls' dance more than my parents' prayers; they dance with love, while parents just say prayers out of...",
      "dancer": "Ali Shariati"
    },
    {
      "quote":
          "I praise dance for freeing us from isolation, demanding a whole, clear spirit anchored in life\u2019s center. Learn to dance.",
      "dancer": "Saint Augustine"
    },
    {
      "quote":
          "My goal was to be the best dancer I could be\u2014not famous or wealthy. From discipline came freedom and calm.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "Misfortunes from faulty bodily carriage can only be fixed early; habits deepen with age and become incurable.",
      "dancer": "Jean Georges Noverre"
    },
    {
      "quote":
          "I learned to love dancing for its own sake, not just to become a ballerina.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "Discovery comes from the unknown, not from order, which is something we already know.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "I use dancing to embellish, extend or enlarge upon an existing emotion.",
      "dancer": "Gower Champion"
    },
    {
      "quote":
          "I learned to watch dancers, count steps, and read choreographers' faces to grasp their intention and learn quickly.",
      "dancer": "Liza Minnelli"
    },
    {
      "quote": "I was born from a boombox.\u00a0 My heart is a dancer.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "I was very happy that I was as normal as possible before I went into serious dance.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "I can teach an average man to dance well, but not give him the fire, grace, and soul of true pantomime.",
      "dancer": "Jean Georges Noverre"
    },
    {
      "quote": "I would believe only in a God that knows how to dance.",
      "dancer": "Friedrich Nietzsche"
    },
    {
      "quote":
          "I don\u2019t use \"modern dance\" for my work\u2014I simply think of it as dancing, as moving.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "These dances are food for the eye, evoking images solved not by the brain, but by the senses and spectator\u2019s eye.",
      "dancer": "Paul Taylor"
    },
    {
      "quote":
          "Forget self-display; fully absorb yourself in the dance and become one with even the classical variation.",
      "dancer": "Anthony Tudor"
    },
    {
      "quote":
          "I love dance deeply but struggle too; what revives me is the rebirth of energy when creativity awakens.",
      "dancer": "Ann Halprin"
    },
    {
      "quote":
          "Perfection is reached not when nothing can be added, but when nothing can be taken away.",
      "dancer": "Maria Tallchief"
    },
    {"quote": "If I can not dance, I shall die!", "dancer": "Anna Pavlova"},
    {
      "quote": "If I can\u2019t dance in heaven, let me live here forever.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "If I could tell you what it meant, there would be no point dancing it.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote": "If I have to explain dancing to you, you won\u2019t get it.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "If I see a human body on the stage, I don\u2019t see it as an abstraction.\u00a0 I see it as a body.",
      "dancer": "Anthony Tudor"
    },
    {
      "quote":
          "If it were not for dreams there would not be such a thing as ballet, the cruelest of the performing arts.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "A dancer\u2019s gift blends beautiful form, spirit, joy, integrity, ambition, and an abstract quest for perfection.",
      "dancer": "Lincoln Kirstein"
    },
    {
      "quote":
          "If our ballets are dull and lifeless, it's less the art's fault than the artist's.",
      "dancer": "Jean George Noverre"
    },
    {
      "quote":
          "If the dance is right, there shouldn\u2019t be a single superfluous movement.",
      "dancer": "Fred Astaire"
    },
    {
      "quote":
          "If theater is ritual, dance is too\u2014a thread to the world, free of fears, where you enjoy being you.",
      "dancer": "Paulo Coelho"
    },
    {
      "quote":
          "If you can\u2019t get rid of the skeleton in your closet, you\u2019d best teach it to dance.",
      "dancer": "George Bernard Shaw"
    },
    {
      "quote": "If you dance with your heart your body will follow.",
      "dancer": "Mia Michaels"
    },
    {
      "quote":
          "A dancer's body is the music in silence and an extension of sound when the music plays.",
      "dancer": "Judith Jamison"
    },
    {
      "quote":
          "If you want to dance seriously, do.\u00a0 You must think about it day and night, dream about it, desire it.",
      "dancer": "Christa Justus"
    },
    {
      "quote":
          "If you\u2019ve got nothing to dance about, find a reason to sing.",
      "dancer": "Melody Carstairs"
    },
    {
      "quote":
          "I\u2019m not ashamed of heroic dreams. If we dance briefly on earth, let each be an Artemis, Odysseus, Zeus, or Aphrodite.",
      "dancer": "Roman Payne"
    },
    {
      "quote":
          "I\u2019m not one who divides music, dance or art into various categories.\u00a0 Either something works, or it doesn\u2019t.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "In a dancer lives reverence for the miracle of small, beautiful bones and their delicate strength.",
      "dancer": "Martha Graham"
    },
    {
      "quote": "In couple dances, gentlemen, hold onto her like you like her.",
      "dancer": "Richard Duree"
    },
    {
      "quote": "In life, as in dance, grace glides on blistered feet.",
      "dancer": "Alice Abrams"
    },
    {
      "quote":
          "To achieve sublime art, dancers must train both mind and body, yet often only the body gets focus, leading one astray.",
      "dancer": "Jean George Noverre"
    },
    {
      "quote":
          "To dance well, turning the thigh outward is key, though naturally men tend to do the opposite.",
      "dancer": "Jean George Noverre"
    },
    {"quote": "In swing, whatever works is right.", "dancer": "Source Unknown"},
    {
      "quote":
          "In pivotal moves where partners switch lead, power shifts like wrestlers\u2014dominance is fragile, control a three-dimens...",
      "dancer": "Richard Martin"
    },
    {
      "quote":
          "It takes two: speaker and listener, you and audience. After long work, the goal is to transport people.",
      "dancer": "Gillian Murphy"
    },
    {
      "quote":
          "It is more important who they are as people and only then is it important who they are as dancers.",
      "dancer": "Marcia Haydee"
    },
    {
      "quote":
          "It is not so much upon the number of exercises, as the care with which they are done, that progress and skill depend.",
      "dancer": "August Bournonville"
    },
    {
      "quote":
          "Dance is beautiful not for its movements, but for the emotions that inspire them.",
      "dancer": "Kristy Nilsson"
    },
    {
      "quote":
          "It is shameful that dancing should forsake its power over the mind, seeking only to please the sight.",
      "dancer": "Jean Geroge Noverre"
    },
    {
      "quote":
          "It is through strength of technique that the body stays in possession of music.",
      "dancer": "Arlene Croce"
    },
    {
      "quote":
          "It takes ten years to truly master dancing\u2014handling the body and material until you know them completely.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Anna Pavlova opened the world to ballet, pioneering its audience and leaving lasting inspiration beyond dance.",
      "dancer": "Hilda Dutsova"
    },
    {
      "quote":
          "The heart afraid to break never learns to dance; the soul afraid to die never learns to live.",
      "dancer": "Bette Midler"
    },
    {
      "quote":
          "It\u2019s true of all great artists that the more you see, the more you want to see.",
      "dancer": "Peter Anastos"
    },
    {
      "quote":
          "It\u2019s a wonderful thing to be able to dance, tell your body what you want it to do.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote":
          "It\u2019s extremely arrogant and foolish to think you can ever outwit your audience.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "Dance is a time capsule, a seed that grows into a huge tree\u2014everyone's in it, but it takes time to blossom.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "It\u2019s not magic! It\u2019s physics.\u00a0 The speed of the turn is what keeps you upright.",
      "dancer": "Deborah Bull"
    },
    {
      "quote":
          "It\u2019s not the turning that\u2019s hard in pirouettes.\u00a0 It\u2019s that you\u2019ve got to keep on doing it.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "It\u2019s what I always wanted to do, to show the laughter, the fun the joy of dance.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Jumping boulders with a heavy pack is easier than it sounds; you just can\u2019t fall once in the dance\u2019s rhythm.",
      "dancer": "Jack Kerouac"
    },
    {
      "quote":
          "Kids:\u00a0 they dance before they learn there is anything that isn\u2019t music.",
      "dancer": "William Edgar Stafford"
    },
    {
      "quote":
          "Lady Dance\u2019s song didn\u2019t stop death, only the fear of it\u2014her dance freed me from death\u2019s rule.",
      "dancer": "Jackie French"
    },
    {
      "quote":
          "Learning to walk frees you; learning to dance lets you fully express your true self.",
      "dancer": "Melissa Hayden"
    },
    {
      "quote":
          "Letting go of perfectionism, so ingrained in the nature of a ballet dancer, can be the most difficult thing.",
      "dancer": "Source Unknown"
    },
    {
      "quote": "Life is a dance, from one stage to the next.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Life is short and there will always be dirty dishes, so let\u2019s dance.",
      "dancer": "James Howe"
    },
    {
      "quote":
          "Life is sweet when you pay attention.\u00a0 When it doesn\u2019t seem sweet, put a sticker on your nose and do a funky dance.",
      "dancer": "Whitney Scott"
    },
    {
      "quote": "Life is the dancer and you are the dance.",
      "dancer": "Eckhart Tolle"
    },
    {
      "quote":
          "Life isn\u2019t about waiting for the storm to be over, it\u2019s about learning how to dance in the rain.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Life may not be the party that we hoped for\u2026But while we\u2019re here, we should dance.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Light quirks of music, broken and uneven, make the soul dance upon a jig to Heav\u2019n.",
      "dancer": "Alexander Pope"
    },
    {
      "quote":
          "Live your truth, express love, share joy, chase dreams, walk your talk, dance, and embrace your blessings.",
      "dancer": "Steve Maraboli"
    },
    {
      "quote":
          "The key to my success is truly feeling goodwill for my audience\u2014eyes can be fooled, but not hearts.",
      "dancer": "Howard Thurston"
    },
    {
      "quote": "Love is a lot like dancing; you just surrender to the music.",
      "dancer": "Pierce Brosnan"
    },
    {
      "quote":
          "Love fuels creativity and true success; it's about passion and serving what you love, not fame or fortune.",
      "dancer": "Tommy Tune"
    },
    {
      "quote":
          "Man speaks as mind, sings as emotion, then dances\u2014the Dionysian ecstasy that carries all away.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote": "Many of the simplest exercises become harder in the center.",
      "dancer": "Camilla Jessel"
    },
    {
      "quote": "Master technique and then forget about it and be natural.",
      "dancer": "Anna Pavlova"
    },
    {
      "quote":
          "Minor things can become moments of great revelation when encountered for the first time.",
      "dancer": "Dame Margot Fonteyn"
    },
    {
      "quote":
          "Most talented dancers live moment to moment, measuring time in brief moments onstage as their superselves.",
      "dancer": "Paul Taylor"
    },
    {
      "quote":
          "Most people think of ballet as children in little tutus. They don\u2019t know it is sweat, blood and tears as well!",
      "dancer": "Nan Keating"
    },
    {
      "quote":
          "Movement never lies. It is a barometer telling the state of the soul\u2019s weather to all who can read it.",
      "dancer": "Martha Graham"
    },
    {
      "quote": "Movement without meaning is just exercise.",
      "dancer": "Marie Brooks"
    },
    {
      "quote":
          "Music begins to atrophy when it departs too far from the dance.",
      "dancer": "Ezra Pound"
    },
    {
      "quote":
          "Musicality is when the dancers\u2019 movements appear to create the music \u2013 and not the other way around.",
      "dancer": "Kristy Nilsson"
    },
    {
      "quote": "My muse must come to me on union time.",
      "dancer": "George Balanchine"
    },
    {
      "quote": "Nice men marry dancers.\u00a0 Real men become Dancers!",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "No artist is ahead of his time.\u00a0 He is time; the others are just behind the times.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "No dancer can watch Fred Astaire and not know that we all should have been in another business.",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote":
          "The farther one goes, the more obstacles arise, revealing true artists' doubts while fools believe they know all.",
      "dancer": "Jean George\u00a0Noverre"
    },
    {
      "quote":
          "No one can arrive from being talented alone. God gives talent; work transforms talent into genius.",
      "dancer": "Anna Pavlova"
    },
    {
      "quote":
          "Nobody cares if you can\u2019t dance well.\u00a0 Just get up and dance.",
      "dancer": "Dave Barry"
    },
    {
      "quote":
          "Movement and gesture reveal the inner self more clearly than words or art; when you move, you are truly seen.",
      "dancer": "Doris Humphrey"
    },
    {
      "quote":
          "The Dance is love, pure and true; I dance not to music, but to the rhythm of my soul.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote":
          "O body swayed to music; O brightening glance; How can we know the dancer from the dance?",
      "dancer": "William Butler Yeats"
    },
    {
      "quote": "Of course I have an ATTITUDE, I\u2019m a dancer!",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "On dancing on pointe:\u00a0 Why don\u2019t they just get taller girls?",
      "dancer": "Henny Youngman"
    },
    {
      "quote":
          "On the pli\u00e9 and r\u00e9lev\u00e9 is based the whole structure of the classical ballet.",
      "dancer": "Christian Johansson"
    },
    {
      "quote":
          "Great artists may lack perfect technique but possess magnetism\u2014a natural, charismatic expression of inner feelings.",
      "dancer": "Fernando Bujones"
    },
    {
      "quote":
          "One can never consent to creep when one feels an impulse to soar.",
      "dancer": "Helen Keller"
    },
    {
      "quote":
          "One is born a dancer; no teacher or training can create exceptional talent where none exists.",
      "dancer": "George Balanchine"
    },
    {
      "quote": "Only angels and ballerinas dance on their toes.",
      "dancer": "David Ira Rottenberg"
    },
    {
      "quote":
          "Our rhythms are the cosmos' music within us, guiding our dance even when we can't name the tune.",
      "dancer": "Deepak Chopra"
    },
    {
      "quote":
          "Our classes are practice, sneakers our gear, teacher our coach, performances our matches. Failure won't win.",
      "dancer": "Vala Yankovski"
    },
    {
      "quote":
          "Our pointe shoes are our instruments; if my feet hurt, my mind goes there. I keep six pairs for different acts.",
      "dancer": "Nina Ananiashvili"
    },
    {
      "quote":
          "Our profession creates illusions; it's not about a perfect body, but dancing to look perfect.",
      "dancer": "Wilheim Burmann"
    },
    {
      "quote": "People come to see beauty, and I dance to give it to them.",
      "dancer": "Judith Jamison"
    },
    {
      "quote":
          "People see dancers as jewels or cut-outs, but we have blood, guts, and go through Hell.",
      "dancer": "Susan Jaffe"
    },
    {
      "quote":
          "Persevere, don\u2019t let someone tell you\u2019re not good. This business is very subjective.",
      "dancer": "Tomas Schramek"
    },
    {
      "quote":
          "Plie is the first thing you learn and the last thing you master.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote": "Poetry is to prose as dancing is to walking.",
      "dancer": "John Wain"
    },
    {
      "quote":
          "Poise is the finest balance, aligning body and mind to a delicate point where action ends and rest begins.",
      "dancer": "Ruby Ginner"
    },
    {
      "quote": "Practice is a means of inviting the perfection desired.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Put a man and a girl on stage and there is already a story; a man and two girls, there\u2019s already a plot.",
      "dancer": "George Balanchine"
    },
    {
      "quote": "Real men don\u2019t lift weights, they lift women.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Backstage, a ballerina\u2019s life is physical agony, eased only by the euphoria of performance, awe for outsiders.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "She would be half a planet away, floating in a turquoise sea, dancing by moonlight to flamenco guitar.",
      "dancer": "Jane Fitch"
    },
    {
      "quote":
          "Many dancers focus on looks over self, losing connection and limiting true artistic expression.",
      "dancer": "Alonzo King"
    },
    {
      "quote":
          "A dancer should move you deeply, like Isadora Duncan did\u2014a raised arm enough to bring tears.",
      "dancer": "Pauline Koner"
    },
    {
      "quote":
          "Many dancers expect magic on stage but don't work fully in rehearsal, missing what makes a performance remarkable.",
      "dancer": "Benjamin Harkarvy"
    },
    {
      "quote":
          "Socrates learned to dance when he was seventy because he felt that an essential part of himself had been neglected.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "Some men have thousands of reasons why they cannot do what they want to, when all they need is one reason why they can.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Some people seem to think that good dancers are born, but all the good dancers I have known are taught or trained.",
      "dancer": "Fred Astaire"
    },
    {
      "quote":
          "Dancers work as hard as policemen\u2014always alert and tense\u2014but policemen don't have to be beautiful too.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "Sometimes I feel conflicted, but seeing great dancing reignites the flame like an old love.",
      "dancer": "Ann Reinking"
    },
    {
      "quote":
          "Stifling an urge to dance is bad for your health \u2013 it rusts your spirit and your hips.",
      "dancer": "Adabella Radici"
    },
    {
      "quote":
          "Style is an afterthought, a maze formed by digging. Don\u2019t stare at the finger, look where it\u2019s pointing.",
      "dancer": "Alonzo King"
    },
    {
      "quote":
          "Success is living fully in the moment, not in hindsight or others' praise, to truly feel your achievements.",
      "dancer": "Tommy Tune"
    },
    {
      "quote":
          "Talk about dance?\u00a0 Dance is not something to talk about.\u00a0 Dance is to dance.",
      "dancer": "Peter Saint James"
    },
    {
      "quote":
          "Technical perfection is insufficient. It is an orphan without the true soul of the dancer.",
      "dancer": "Sylvie Guillem"
    },
    {
      "quote":
          "Technique \u2013 bodily control \u2013 must be mastered only because the body must not stand in the way of the soul\u2019s expression.",
      "dancer": "La Meri"
    },
    {
      "quote":
          "Technique is what you fall back on when you run out of inspiration.",
      "dancer": "Rudolf Nureyev"
    },
    {
      "quote":
          "Technique helps you dance well and feel good to your partner; style makes it look good to partner and audience.",
      "dancer": "David Barker"
    },
    {
      "quote": "The abuse of the best things is always detrimental.",
      "dancer": "Jean Georege Noverre"
    },
    {
      "quote":
          "Actors must command their bodies to embody characters; dancers study emotion so every move holds meaning.",
      "dancer": "Ruby Ginner"
    },
    {
      "quote": "The artistic path is a fearless occupation.",
      "dancer": "Alonzo King"
    },
    {
      "quote":
          "The audience hears the music and sees you being it. Dance is music made visible. You are the music!",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "The ballet is a purely female thing.\u00a0 It is a woman, a garden of beautiful flowers, and man is the gardener.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "The Ballet toe shoe is one of the few instruments of torture to survive intact into our time.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "The better dancers get, the crazier they are.\u00a0 Or free, if you don\u2019t like crazy.",
      "dancer": "James Waring"
    },
    {"quote": "The body says what words cannot.", "dancer": "Martha Graham"},
    {
      "quote":
          "The choreographer and dancer reach the audience through the eye, creating illusions that captivate like a magician.",
      "dancer": "George Balanchine"
    },
    {
      "quote":
          "A choreographer starts from personal inspiration, trusting the ballet to succeed or fail; if it reaches the audience,...",
      "dancer": "Gerald Arpino"
    },
    {
      "quote":
          "Dance exists in body movement\u2014both in the dancer\u2019s motion and the spectator\u2019s physical response.",
      "dancer": "John Martin"
    },
    {
      "quote":
          "The Dance instills in you something that sets you apart.\u00a0 Something heroic and remote.",
      "dancer": "Edgar Degas"
    },
    {
      "quote": "The dance is a poem of which each movement is a word.",
      "dancer": "Mata Hari"
    },
    {
      "quote":
          "Dance is the mother of arts, living simultaneously in time and space, unlike music, poetry, painting, or architecture.",
      "dancer": "Curt Sachs"
    },
    {
      "quote":
          "The dance world is small and intense, echoing itself\u2014it needs exposure to new ideas.",
      "dancer": "Siobhan Davies"
    },
    {
      "quote":
          "Dance, like acting, is kinesthetic art\u2014awareness of tension, balance, and movement are the dancer's tools.",
      "dancer": "Rudolf Arnheim"
    },
    {
      "quote":
          "The dance, more than any other art, lives through the genius of its interpreters.",
      "dancer": "Lillian Moore"
    },
    {
      "quote":
          "The dancer\u2019s body is the soul\u2019s light; true dance is serene, unfolding emotion like a seed, rising with promise.",
      "dancer": "Isadora Duncan"
    },
    {
      "quote":
          "The deep art must be guarded like a miser with money, an addict with dope, a lover with their love.",
      "dancer": "Alonzo King"
    },
    {
      "quote":
          "Most dancers lack wisdom and taste due to poor education, focusing on steps without grace or meaning.",
      "dancer": "Jean George Noverre"
    },
    {
      "quote":
          "Habits cause many defects; children often disfigure their physique by standing or playing unevenly, straining but not...",
      "dancer": "Jean George Noverre"
    },
    {
      "quote": "The essence of all art is to have pleasure in giving pleasure.",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote":
          "Expression comes from within, between earth and heaven; when running, one should seem to float.",
      "dancer": "Natalya Makarova"
    },
    {
      "quote":
          "I first choreographed in my dark living room, music blasting, moving without seeing\u2014I had to start in the dark.",
      "dancer": "Judith Jamison"
    },
    {
      "quote":
          "The higher you go, the more mistakes are allowed; at the top, too many become your style.",
      "dancer": "Fred Astaire"
    },
    {
      "quote":
          "The journey between who you once were, and who you are now becoming, is where the dance of life really takes place.",
      "dancer": "Barbara De Angelis"
    },
    {
      "quote":
          "The main thing is dancing; I'll keep dancing till the last moment, the last drop, before it withers away.",
      "dancer": "Rudolph Nureyev"
    },
    {
      "quote":
          "Marquesan girls dance fully\u2014their feet, arms, hands, fingers, even their eyes seem to dance within their heads.",
      "dancer": "Herman Melville"
    },
    {
      "quote":
          "The mechanics of \u00e9paulement are what gives ballet its inner transitions.",
      "dancer": "William Forsythe"
    },
    {
      "quote":
          "The mirror is not you.\u00a0 The mirror is you looking at yourself.",
      "dancer": "George Balanchine"
    },
    {
      "quote": "The more you understand the music, the easier you can dance.",
      "dancer": "Orlando Gutinez"
    },
    {
      "quote":
          "The key in dance discipline is willing devotion, turning class from drudgery into moments of true dancing.",
      "dancer": "Merce Cunningham"
    },
    {
      "quote":
          "The mother of dance is melody, giving all; the father is rhythm, strong and leading like a true dad.",
      "dancer": "Tayyar Akdeniz"
    },
    {
      "quote":
          "The key lesson: take your work seriously, but not yourself. The first is vital; the second, disastrous.",
      "dancer": "Dame Margot Fonteyn"
    },
    {
      "quote": "The only thing I fear more than change is no change.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "The physical language of the body is so much more powerful than words.",
      "dancer": "Bill Irwin"
    },
    {
      "quote":
          "The problem is not making up the steps but deciding which ones to keep.",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote":
          "The purpose of art is higher than art. What we are really interested in are masterpieces of humanity.",
      "dancer": "Alonzo King"
    },
    {
      "quote":
          "A great dancer is rarer than great artists, blending music, painting, sculpture, architecture, and acting in one.",
      "dancer": "Subhas Chandran"
    },
    {
      "quote":
          "The teacher doesn\u2019t teach but stimulates, awakening a hunger for self-education within the person.",
      "dancer": "Murray Louis"
    },
    {
      "quote":
          "The trained dancer needs grace, Olympic-level leaps, tightrope balance, and panther-like strength and agility.",
      "dancer": "Camilla Jessel"
    },
    {
      "quote":
          "The aim of dance is to move the whole being in harmony, swept by rhythms of music, nature, and wind.",
      "dancer": "Ruby Ginner"
    },
    {
      "quote":
          "\u2018Figure\u2019 in choreography means a momentary body attitude or a fragment of a dance.",
      "dancer": "Sue Ellen Campbell"
    },
    {
      "quote":
          "The world loves clones and knock-offs, but without your voice in a relationship, you don\u2019t matter.",
      "dancer": "Alonzo King"
    },
    {
      "quote":
          "Three dancers: those who see dance as gymnastic drill; those who express feelings; and those who surrender to soul's ...",
      "dancer": "Isadora Duncan"
    },
    {
      "quote": "There are short-cuts to happiness, and dancing is one of them.",
      "dancer": "Vicki Baum"
    },
    {
      "quote":
          "There are times when the simple dignity of movement can fulfill the function of a volume of words.",
      "dancer": "Doris Humphrey"
    },
    {
      "quote":
          "Classical ballet has two elements: quantity (how much a dancer can do) and quality (how well they do it).",
      "dancer": "Igor Schwezof"
    },
    {
      "quote":
          "A young artist must bring something from within to the stage to truly give and receive.",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote":
          "There is a bit of insanity in dancing that does everybody a great deal of good.",
      "dancer": "Edwin Denby"
    },
    {
      "quote":
          "We must find our own song and dance wildly, stirring the yearning for a solitary voyage.",
      "dancer": "Barbara Lazear Ascher"
    },
    {
      "quote":
          "There is only one success \u2013 to be able to spend your life in your own way.",
      "dancer": "Christopher Morley"
    },
    {
      "quote":
          "There was never a merry world since the fairies left off dancing.",
      "dancer": "John Selden"
    },
    {
      "quote":
          "We couldn\u2019t make a living from dance, but we loved it\u2014surrounded by music, dancing, and joy.",
      "dancer": "Alvin Ailey"
    },
    {
      "quote":
          "There\u2019s just something about dance, \u2026 It\u2019s like a primal thing in all of us.",
      "dancer": "Patrick Swayze"
    },
    {
      "quote":
          "There\u2019s nothing more exciting than getting to create a vision in my head inspired by the dancers I\u2019m working with.",
      "dancer": "Chris Scott"
    },
    {
      "quote":
          "They dined on mince and quince with a runcible spoon; hand in hand, they danced by moonlight on the sand.",
      "dancer": "Edward Lear"
    },
    {
      "quote":
          "They\u2019re not particular about whether you\u2019re playing a flatted fifth or a ruptured 129th as long as they can dance to it.",
      "dancer": "Dizzy Gillespie"
    },
    {
      "quote":
          "The foot, small yet bearing your weight, is a miracle; dance is a celebration of that miracle.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "This art, born of genius and good taste, can become beautiful and varied to an infinite degree.",
      "dancer": "Jean George Noverre"
    },
    {
      "quote":
          "This path isn\u2019t easy for many; you must be either hopelessly passionate or very foolish.",
      "dancer": "Twyla Tharp"
    },
    {
      "quote":
          "Finding what you want is like tracking what resists. It takes time to perfect a memorable dance.",
      "dancer": "Fred Astaire"
    },
    {
      "quote": "Those move easiest who have learned to dance.",
      "dancer": "Alexander Pope"
    },
    {
      "quote":
          "Those who danced were thought to be quite insane by those who could not hear the music.",
      "dancer": "Angela Monet"
    },
    {
      "quote":
          "Thousands of emotions well up inside me throughout the day.\u00a0 They are released when I dance.",
      "dancer": "Abraham Lincoln"
    },
    {
      "quote":
          "To be an artist requires many absolute gifts and a courageous, brave soul that dares and defies.",
      "dancer": "Kate Chopin"
    },
    {
      "quote":
          "To change the world, you must first change yourself. And baby, that\u2019s hard enough.",
      "dancer": "Alonzo King"
    },
    {
      "quote":
          "To dance is to be larger, more beautiful, more powerful\u2014glory on earth, yours for the taking.",
      "dancer": "Agnes De Mille"
    },
    {
      "quote":
          "To dance is to challenge the body and self, creating movement that penetrates inner sensibilities or resists it.",
      "dancer": "Katherine Litz"
    },
    {
      "quote":
          "To dance is to reach for a word unknown, sing the heartsong of generations, and feel a moment\u2019s meaning.",
      "dancer": "Beth Jones"
    },
    {
      "quote":
          "To dance as the artist\u2019s own spirit, expressing pure vision in silent beauty, is the highest form of dance.",
      "dancer": "Ruby Ginner"
    },
    {
      "quote":
          "To learn to dance by practicing dancing or to learn to live by practicing living, the principles are the same.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "To me, boxing is like a ballet, except there\u2019s no music, no choreography, and the dancers hit each other.",
      "dancer": "Jack Handey"
    },
    {
      "quote":
          "To touch, to move, to inspire.\u00a0 This is the true gift of dance.",
      "dancer": "Aubrey Lynch"
    },
    {
      "quote": "To watch us dance is to hear our hearts speak.",
      "dancer": "Hopi Indian Saying"
    },
    {
      "quote": "Treat each class as if it were your first.",
      "dancer": "Suzanne Farrell"
    },
    {
      "quote": "True art consists in concealing art.",
      "dancer": "Jean George Noverre"
    },
    {
      "quote":
          "Try to be fearless, because fear can inhibit you and keep you from a life.",
      "dancer": "Miranda Weese"
    },
    {"quote": "When life gives you lemons, DANCE.", "dancer": "Source Unknown"},
    {
      "quote":
          "We do not always dance because we are happy, but we dance and cannot help but become happy.",
      "dancer": "Source Unknown"
    },
    {
      "quote":
          "We should consider every day lost on which we have not danced at least once.",
      "dancer": "Friedrich Wilhelm Nietzsche"
    },
    {
      "quote":
          "If you can dance & be free and not be embarrassed, you can rule the world.",
      "dancer": "Ilyas Kassam"
    },
    {
      "quote":
          "We\u2019re fools whether we dance or not, so we might as well dance.",
      "dancer": "Japanese Proverb"
    },
    {
      "quote":
          "What is expressive in dance is how the dancer moves and exhibits her body, not her opinions or thoughts.",
      "dancer": "Edwin Denby"
    },
    {
      "quote":
          "Life may not be the party we hoped for, but while we're here we should dance.",
      "dancer": "Edward Villella"
    },
    {
      "quote": "Dance like no one is watching. Because they're not.",
      "dancer": "Anna Pavlova"
    },
    {
      "quote":
          "Miss one class, I know. Miss two, my teacher knows. Miss three, the audience knows.",
      "dancer": "Rudolf Nureyev"
    },
    {
      "quote":
          "When life gets you down, improvise as if crawling was part of the choreography.",
      "dancer": "Iveta Cherneva"
    },
    {
      "quote":
          "When one lifts a ballerina, it is not her weight but her nature that causes the problem.",
      "dancer": "Maris Liepa"
    },
    {
      "quote":
          "When the music and dance create with accord\u2026their magic captivates both the heart and the mind.",
      "dancer": "Jean Georges Noverre"
    },
    {
      "quote":
          "When we give ourselves over completely to the spirit of the dance, it becomes a prayer.",
      "dancer": "Gabrielle Roth"
    }
  ];
  final item = quotes[math.Random().nextInt(quotes.length)];
  return '${item['quote']}\n— ${item['dancer']}';
}
