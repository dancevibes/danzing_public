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
          "The trained dancer needs grace, Olympic-level leaps, tightrope balance, and panther-like strength and agility.",
      "dancer": "Camilla Jessel",
    },
    {
      "quote":
          "The aim of dance is to move the whole being in harmony, swept by rhythms of music, nature, and wind.",
      "dancer": "Ruby Ginner",
    },
    {
      "quote":
          "The world loves clones and knock-offs, but without your voice in a relationship, you don’t matter.",
      "dancer": "Alonzo King",
    },
    {
      "quote":
          "Three dancers: those who see dance as gymnastic drill; those who express feelings; and those who surrender to soul's ...",
      "dancer": "Isadora Duncan",
    },
    {
      "quote":
          "There are times when the simple dignity of movement can fulfill the function of a volume of words.",
      "dancer": "Doris Humphrey",
    },
    {
      "quote":
          "Classical ballet has two elements: quantity (how much a dancer can do) and quality (how well they do it).",
      "dancer": "Igor Schwezof",
    },
    {
      "quote":
          "A young artist must bring something from within to the stage to truly give and receive.",
      "dancer": "Mikhail Baryshnikov",
    },
    {
      "quote":
          "There is a bit of insanity in dancing that does everybody a great deal of good.",
      "dancer": "Edwin Denby",
    },
    {
      "quote":
          "We couldn’t make a living from dance, but we loved it—surrounded by music, dancing, and joy.",
      "dancer": "Alvin Ailey",
    },
    {
      "quote":
          "There’s just something about dance, … It’s like a primal thing in all of us.",
      "dancer": "Patrick Swayze",
    },
    {
      "quote":
          "There’s nothing more exciting than getting to create a vision in my head inspired by the dancers I’m working with.",
      "dancer": "Chris Scott",
    },
    {
      "quote":
          "They’re not particular about whether you’re playing a flatted fifth or a ruptured 129th as long as they can dance to it.",
      "dancer": "Dizzy Gillespie",
    },
    {
      "quote":
          "The foot, small yet bearing your weight, is a miracle; dance is a celebration of that miracle.",
      "dancer": "Martha Graham",
    },
    {
      "quote":
          "This art, born of genius and good taste, can become beautiful and varied to an infinite degree.",
      "dancer": "Jean George Noverre",
    },
    {
      "quote":
          "This path isn’t easy for many; you must be either hopelessly passionate or very foolish.",
      "dancer": "Twyla Tharp",
    },
    {
      "quote":
          "Finding what you want is like tracking what resists. It takes time to perfect a memorable dance.",
      "dancer": "Fred Astaire",
    },
    {
      "quote":
          "To change the world, you must first change yourself. And baby, that’s hard enough.",
      "dancer": "Alonzo King",
    },
    {
      "quote":
          "To dance is to be larger, more beautiful, more powerful—glory on earth, yours for the taking.",
      "dancer": "Agnes De Mille",
    },
    {
      "quote":
          "To dance is to challenge the body and self, creating movement that penetrates inner sensibilities or resists it.",
      "dancer": "Katherine Litz",
    },
    {
      "quote":
          "To dance as the artist’s own spirit, expressing pure vision in silent beauty, is the highest form of dance.",
      "dancer": "Ruby Ginner",
    },
    {
      "quote":
          "To learn to dance by practicing dancing or to learn to live by practicing living, the principles are the same.",
      "dancer": "Martha Graham",
    },
    {
      "quote": "To touch, to move, to inspire. This is the true gift of dance.",
      "dancer": "Aubrey Lynch",
    },
    {
      "quote": "Treat each class as if it were your first.",
      "dancer": "Suzanne Farrell",
    },
    {
      "quote": "True art consists in concealing art.",
      "dancer": "Jean George Noverre",
    },
    {
      "quote":
          "Try to be fearless, because fear can inhibit you and keep you from a life.",
      "dancer": "Miranda Weese",
    },
    {
      "quote":
          "What is expressive in dance is how the dancer moves and exhibits her body, not her opinions or thoughts.",
      "dancer": "Edwin Denby",
    },
    {
      "quote":
          "Life may not be the party we hoped for, but while we're here we should dance.",
      "dancer": "Edward Villella",
    },
    {
      "quote": "Dance like no one is watching. Because they're not.",
      "dancer": "Anna Pavlova",
    },
    {
      "quote":
          "Miss one class, I know. Miss two, my teacher knows. Miss three, the audience knows.",
      "dancer": "Rudolf Nureyev",
    },
    {
      "quote":
          "When one lifts a ballerina, it is not her weight but her nature that causes the problem.",
      "dancer": "Maris Liepa",
    },
    {
      "quote":
          "When the music and dance create with accord…their magic captivates both the heart and the mind.",
      "dancer": "Jean Georges Noverre",
    },
    {
      "quote":
          "When we give ourselves over completely to the spirit of the dance, it becomes a prayer.",
      "dancer": "Gabrielle Roth",
    },
    {"quote": "Being nervous just means you care.", "dancer": ""},
    {
      "quote": "If you're the best in the room, you're in the wrong room.",
      "dancer": "",
    },
    {
      "quote":
          "Even if you feel like the worst in the room, at least you're in the room.",
      "dancer": "",
    },
    {
      "quote": "You will never be perfect because perfect doesn't exist.",
      "dancer": "",
    },
  ];

  if (quotes.isEmpty) return null;

  final item = quotes[math.Random().nextInt(quotes.length)];
  final quote = item['quote']!;
  final dancer = item['dancer']!;

  return dancer.isEmpty ? quote : '$quote\n— $dancer';
}
