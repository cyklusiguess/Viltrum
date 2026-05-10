package;

#if desktop
import Discord.DiscordClient;
#end
import flixel.FlxG;
import flixel.input.keyboard.FlxKey;
import flixel.addons.transition.FlxTransitionableState;
import lime.app.Application;

class TitleState extends MusicBeatState
{
    public static var muteKeys:Array<FlxKey> = [FlxKey.ZERO];
    public static var volumeDownKeys:Array<FlxKey> = [FlxKey.NUMPADMINUS, FlxKey.MINUS];
    public static var volumeUpKeys:Array<FlxKey> = [FlxKey.NUMPADPLUS, FlxKey.PLUS];

    public static var initialized:Bool = false;
    public static var closedState:Bool = false;

    override public function create():Void
    {
        Paths.clearStoredMemory();
        Paths.clearUnusedMemory();

        #if LUA_ALLOWED
        Paths.pushGlobalMods();
        #end
        WeekData.loadTheFirstEnabledMod();

        FlxG.game.focusLostFramerate = 60;
        FlxG.sound.muteKeys = muteKeys;
        FlxG.sound.volumeDownKeys = volumeDownKeys;
        FlxG.sound.volumeUpKeys = volumeUpKeys;
        FlxG.keys.preventDefaultKeys = [TAB];

        PlayerSettings.init();

        super.create();

        FlxG.save.bind('funkin', 'ninjamuffin99');
        ClientPrefs.loadPrefs();
        Highscore.load();

        if (!initialized)
        {
            if (FlxG.save.data != null && FlxG.save.data.fullscreen)
                FlxG.fullscreen = FlxG.save.data.fullscreen;

            initialized = true;
        }

        if (FlxG.save.data.weekCompleted != null)
            StoryMenuState.weekCompleted = FlxG.save.data.weekCompleted;

        FlxG.mouse.visible = false;

        #if desktop
        if (!DiscordClient.isInitialized)
        {
            DiscordClient.initialize();
            Application.current.onExit.add(function(exitCode) {
                DiscordClient.shutdown();
            });
        }
        #end

        if (FlxG.sound.music == null)
            FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);

        FlxTransitionableState.skipNextTransIn = true;
        FlxTransitionableState.skipNextTransOut = true;
        closedState = true;
        MusicBeatState.switchState(new MainMenuState());
    }
}