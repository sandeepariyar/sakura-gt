using System;
using System.Linq;
using System.Collections.Generic;
using System.Speech.Recognition;
using System.Speech.Synthesis;

class MomoSpeech {
    [STAThread] static int Main(string[] args) {
        try {
            if(args.Length<1) return 2;
            var mode=args[0];
            if(mode=="say" || mode=="sayfile" || mode=="fixture") {
                if(args.Length!=(mode=="sayfile"?3:2)) return 2;
                using(var speaker=new SpeechSynthesizer()) {
                    var voice=speaker.GetInstalledVoices().FirstOrDefault(v=>v.Enabled && v.VoiceInfo.Culture.Name=="en-GB");
                    if(voice!=null) speaker.SelectVoice(voice.VoiceInfo.Name);
                    speaker.Rate=-1;
                    if(mode=="fixture") { speaker.SetOutputToWaveFile(args[1]);speaker.Speak("make it warmer"); }
                    else {if(mode=="sayfile") speaker.SetOutputToWaveFile(args[2]);speaker.Speak(args[1]);return 0;}
                }
            } else if(mode!="listen") return 2;
            var recognizer=SpeechRecognitionEngine.InstalledRecognizers().FirstOrDefault(r=>r.Culture.TwoLetterISOLanguageName=="en");
            if(recognizer==null) throw new InvalidOperationException("No English desktop recognizer installed");
            using(var engine=new SpeechRecognitionEngine(recognizer)){
                var phrases=new List<string>{"hello","hi Momo","what can you do","make it warmer","a little warmer","turn up the temperature","make it cooler","a little cooler","turn down the temperature","what is the temperature","what's the temperature","turn the lights on","turn the lights off","turn on the lights","turn off the lights","headlights on","headlights off"};
                string[] numbers={"sixteen","seventeen","eighteen","nineteen","twenty","twenty one","twenty two","twenty three","twenty four","twenty five","twenty six","twenty seven","twenty eight","twenty nine","thirty"};
                var direct=new Dictionary<string,string>();
                for(int i=0;i<numbers.Length;i++) foreach(var prefix in new[]{"set temperature to ","set climate to "}) {
                    var name=prefix+numbers[i];phrases.Add(name);direct[name]=prefix+(16+i);
                }
                var grammar=new GrammarBuilder(new Choices(phrases.ToArray()));grammar.Culture=recognizer.Culture;
                engine.LoadGrammar(new Grammar(grammar));
                if(mode=="fixture") engine.SetInputToWaveFile(args[1]);else engine.SetInputToDefaultAudioDevice();
                Console.WriteLine("READY");Console.Out.Flush();
                engine.BabbleTimeout=TimeSpan.FromSeconds(2);
                engine.EndSilenceTimeout=TimeSpan.FromMilliseconds(450);
                var result=engine.Recognize(TimeSpan.FromSeconds(6));
                if(result!=null && result.Confidence>=0.62){
                    var phrase=result.Text.ToLowerInvariant();
                    Console.WriteLine("HEARD:"+(direct.ContainsKey(phrase)?direct[phrase]:phrase));
                }else Console.WriteLine("NO_MATCH");
            }
            return 0;
        }catch(Exception e){Console.Error.WriteLine(e.Message);return 2;}
    }
}