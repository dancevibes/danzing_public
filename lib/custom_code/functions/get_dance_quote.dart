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

String? getDanceQuote(int index) {
  final quotes = [
    {
      "quote":
          "When you dance, your purpose is not to get to a certain place on the floor. It's to enjoy each step along the way.",
      "dancer": "Wayne Dyer"
    },
    {
      "quote": "When you feel like quitting, remember why you started",
      "dancer": "Unknown"
    },
    {
      "quote":
          "Great dancers are not great because of their technique, they are great because of their passion.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Great artists are people who find the way to be themselves in their art.",
      "dancer": "Margot Fonteyn"
    },
    {
      "quote": "To touch, to move, to inspire, This is the true gift of dance.",
      "dancer": "Aubrey Lynch"
    },
    {
      "quote": "Dance is the hidden language of the soul.",
      "dancer": "Martha Graham"
    },
    {
      "quote":
          "Dance is a language beyond words, expressing that for which we have no words.",
      "dancer": "Jennifer De Leon"
    },
    {
      "quote": "It takes an athlete to dance, but an artist to be a dancer.",
      "dancer": "Shanna LeFleur"
    },
    {
      "quote": "Don't dance for the audience, dance for yourself.",
      "dancer": "Bob Fosse"
    },
    {"quote": "Choreography is writing on your feet", "dancer": "Bob Fosse"},
    {
      "quote": "Do it big, do it right, and do it with style",
      "dancer": "Fred Astaire"
    },
    {
      "quote": "Dancing is the world's favorite metaphor",
      "dancer": "Kristy Nilsson"
    },
    {
      "quote":
          "There is a bit of insanity in dancing that does everybody a great deal of good",
      "dancer": "Edwin Denby"
    },
    {
      "quote": "Dance every performance as if it were your last",
      "dancer": "Erik Bruhn"
    },
    {
      "quote": "Any kind of dancing is better than no dancing at all",
      "dancer": "Lynda Barr"
    },
    {
      "quote":
          "I do not try to dance better than anyone else; I only try to dance better than myself",
      "dancer": "Mikhail Baryshnikov"
    },
    {
      "quote": "You dance love, and you dance joy, and you dance dreams",
      "dancer": "Gene Kelly"
    },
    {
      "quote": "The most essential thing in dance devotion is discipline",
      "dancer": "Merce Cunningham"
    },
    {
      "quote": "Art is the only way to run away without leaving home",
      "dancer": "Twyla Tharp"
    },
    {
      "quote": "Dance first, think later. It's the natural order.",
      "dancer": "Samuel Beckett"
    },
    {
      "quote": "If you dance with your heart, your body will follow.",
      "dancer": "Mia Michaels"
    },
    {
      "quote":
          "Those who dance are considered insane by those who cannot hear the music.",
      "dancer": "George Carlin"
    },
    {
      "quote": "Life is the dancer and you are the dance.",
      "dancer": "Eckhart Tolle"
    },
    {
      "quote":
          "Dancing is creating a sculpture that is only visible for a moment.",
      "dancer": "Erol Ozan"
    },
    {
      "quote":
          "Whatever you're curious about, dive into it, understand it, and then rip it apart.",
      "dancer": "Parris Goebel"
    },
    {"quote": "The body says what words cannot.", "dancer": "Martha Graham"},
    {
      "quote": "In a world full of words, let dance do the talking",
      "dancer": "Unknown"
    },
    {"quote": "Dancers are made, not born.", "dancer": "Mikhail Baryshnikov"},
  ];
  return quotes[index % quotes.length]['quote']!;
}
