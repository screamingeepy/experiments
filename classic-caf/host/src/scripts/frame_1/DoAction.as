_level0.myfairy_static = "true";
_level0.music_on = true;

var store = new Object();
var pending = 0;
var copy = new Object();
var util = new Object();
var configNode = null;
var user = null;
var page = null;
var cafClip = null;
var hdrClip = null;
var listener = new Object();
var dialogue = null;

function fetch(key, file)
{
   pending++;
   var lv = new LoadVars();
   lv.onData = function(src)
   {
      store[key] = src;
      pending--;
      if(pending == 0)
      {
         begin();
      }
   };
   lv.load("/host-data/" + file);
}

function readSection(node, target)
{
   var n = node.firstChild;
   while(n != null)
   {
      if(n.firstChild != null)
      {
         target[n.nodeName] = unescape(n.firstChild.nodeValue);
      }
      n = n.nextSibling;
   }
}

function begin()
{
   _level0.FairiesNewFairy = store.FairiesNewFairy;
   _level0.FairiesProfile = store.FairiesProfile;
   var globalsXml = new XML();
   globalsXml.ignoreWhite = true;
   globalsXml.parseXML(store.copy);
   var layoutXml = new XML();
   layoutXml.ignoreWhite = true;
   layoutXml.parseXML(store.layout);
   var n = globalsXml.firstChild.firstChild;
   while(n != null)
   {
      if(n.nodeName == "copy")
      {
         readSection(n, copy);
      }
      if(n.nodeName == "util")
      {
         readSection(n, util);
      }
      n = n.nextSibling;
   }
   n = layoutXml.firstChild.firstChild;
   while(n != null)
   {
      if(n.nodeName == "config")
      {
         configNode = n;
      }
      if(n.nodeName == "copy")
      {
         readSection(n, copy);
      }
      n = n.nextSibling;
   }
   _global._util = util;
   _global._copy = copy;
   _global.quit = function()
   {
      trace("host: quit");
   };
   _global.closeTitle = function()
   {
      trace("host: closeTitle");
   };
   listener.util = util;
   listener.copy = copy;
   listener.config = configNode;
   listener.tinkDebug = function(t)
   {
      trace("tink: " + t);
   };
   listener.setBrightness = function(p)
   {
      cafClip.setBrightness(p);
   };
   listener.onModuleReady = function()
   {
      trace("host: module ready");
   };
   listener.sequence = showSequence;
   listener.tinkText = showTinkText;
   loadHeader();
}

function loadHeader()
{
   hdrClip = createEmptyMovieClip("hdrClip", 3);
   var mcl = new MovieClipLoader();
   var l = new Object();
   l.onLoadInit = function(t)
   {
      trace("host: header loaded");
      startUser();
   };
   l.onLoadError = function(t, e)
   {
      trace("host: header load error " + e);
   };
   mcl.addListener(l);
   mcl.loadClip("data/header.swf", hdrClip);
}

function startUser()
{
   user = new com.disney.fairies.myfairy.UserData();
   user.setListener({onComponentLoaded: function()
   {
      trace("host: user ready, logged_in=" + _root.user.logged_in + " fairies=" + _root.user.num_fairies);
      loadCaf();
   }, tinkDebug: function(t)
   {
      trace("user: " + t);
   }});
}

function loadCaf()
{
   hdrClip.setListener(listener);
   hdrClip.activate();
   hdrClip.init(null, _root.user, new com.disney.fairies.myfairy.AssetPath(hdrClip), null);
   cafClip = createEmptyMovieClip("cafClip", 2);
   var mcl = new MovieClipLoader();
   var l = new Object();
   l.onLoadInit = function(t)
   {
      trace("host: caf loaded");
      t.setListener(listener);
      t.activate();
      page = new com.disney.fairies.myfairy.AssetPath(t);
      t.init(null, _root.user, page, null);
   };
   l.onLoadError = function(t, e)
   {
      trace("host: caf load error " + e);
   };
   mcl.addListener(l);
   mcl.loadClip("data/caf.swf", cafClip);
}

function drawBox(mc, w, h)
{
   mc.beginFill(0xFFF8E0, 100);
   mc.lineStyle(3, 0x7A5A2A, 100);
   mc.moveTo(0, 0);
   mc.lineTo(w, 0);
   mc.lineTo(w, h);
   mc.lineTo(0, h);
   mc.lineTo(0, 0);
   mc.endFill();
}

function showSequence(text, nextLabel, okLabel, obj, fn)
{
   var pages = String(text).split("//");
   var index = 0;
   if(dialogue != null)
   {
      dialogue.removeMovieClip();
   }
   dialogue = _root.createEmptyMovieClip("dialogue", 100);
   dialogue._x = 40;
   dialogue._y = 560;
   drawBox(dialogue, 560, 170);
   dialogue.createTextField("body", 1, 14, 10, 532, 110);
   dialogue.body.multiline = true;
   dialogue.body.wordWrap = true;
   dialogue.body.selectable = false;
   dialogue.createEmptyMovieClip("button", 2);
   dialogue.button._x = 440;
   dialogue.button._y = 128;
   drawBox(dialogue.button, 100, 32);
   dialogue.button.createTextField("label", 1, 0, 6, 100, 22);
   dialogue.button.label.selectable = false;
   var fmt = new TextFormat();
   fmt.font = "Arial";
   fmt.size = 15;
   fmt.color = 0x4A3010;
   var bodyFmt = new TextFormat();
   bodyFmt.font = "Arial";
   bodyFmt.size = 16;
   bodyFmt.color = 0x4A3010;
   fmt.align = "center";
   var show = function()
   {
      var t = pages[index].split("##").join("\n\n");
      _root.dialogue.body.text = t;
      _root.dialogue.body.setTextFormat(bodyFmt);
      _root.dialogue.button.label.text = (index < pages.length - 1) ? nextLabel : okLabel;
      _root.dialogue.button.label.setTextFormat(fmt);
   };
   dialogue.button.onRelease = function()
   {
      index++;
      if(index >= pages.length)
      {
         _root.dialogue.removeMovieClip();
         _root.dialogue = null;
         _root.cafClip.setBrightness(100);
         if(obj != null)
         {
            obj[fn]();
         }
         return undefined;
      }
      show();
   };
   show();
}

function showTinkText(text)
{
   showSequence(text, "Okay", "Okay");
}

fetch("copy", "copy.xml");
fetch("layout", "layout.xml");
fetch("FairiesNewFairy", "FairiesNewFairyResponse.xml");
fetch("FairiesProfile", "FairiesProfileResponse.xml");
stop();
