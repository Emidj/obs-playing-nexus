using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Web.Script.Serialization;
using System.Windows.Forms;
using Microsoft.Win32;
using System.Runtime.InteropServices;

[assembly: AssemblyTitle("OBS Playing NEXUS Setup")]
[assembly: AssemblyProduct("OBS Playing NEXUS")]
[assembly: AssemblyCompany("OBS NEXUS / DjEmiMas")]
[assembly: System.Runtime.Versioning.TargetFramework(".NETFramework,Version=v4.8")]
[assembly: AssemblyVersion("1.2.0.0")]
[assembly: AssemblyFileVersion("1.2.0.0")]
[assembly: AssemblyInformationalVersion("1.2.0")]

internal sealed class OwnedFile { public string Path; public string Hash; public string Original; public string OriginalHash; }
internal sealed class InstallState { public string Product="OBSPlayingNext"; public string Version=Engine.Version; public string Role; public string Target; public string DesktopPath,DesktopHash,DesktopOriginal,DesktopOriginalHash; public List<OwnedFile> Files=new List<OwnedFile>(); }
internal static class Engine {
    internal const string Version="1.2.0";
    internal static string DesktopRoot=Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
    internal static void Shortcut(string destination,string target){Safe(destination);Directory.CreateDirectory(Path.GetDirectoryName(destination));object shell=null,link=null;try{shell=Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell",true));link=shell.GetType().InvokeMember("CreateShortcut",BindingFlags.InvokeMethod,null,shell,new object[]{destination});foreach(var pair in new[]{new[]{"TargetPath",Child(target,"obs-playing-companion.exe")},new[]{"WorkingDirectory",target},new[]{"IconLocation",Child(target,"obs-playing-companion.exe")+",0"},new[]{"Description","OBS Playing Companion"}})link.GetType().InvokeMember(pair[0],BindingFlags.SetProperty,null,link,new object[]{pair[1]});link.GetType().InvokeMember("Save",BindingFlags.InvokeMethod,null,link,null);}finally{if(link!=null)Marshal.FinalReleaseComObject(link);if(shell!=null)Marshal.FinalReleaseComObject(shell);}}
    internal static readonly JavaScriptSerializer Json=new JavaScriptSerializer { MaxJsonLength=64*1024*1024 };
    internal static byte[] Resource(string name) { using(var s=Assembly.GetExecutingAssembly().GetManifestResourceStream(name)) { if(s==null)throw new InvalidDataException(name);using(var m=new MemoryStream()){s.CopyTo(m);return m.ToArray();}} }
    internal static string Hash(byte[] data){using(var h=SHA256.Create())return BitConverter.ToString(h.ComputeHash(data)).Replace("-","");}
    internal static string HashFile(string path){using(var s=File.OpenRead(path))using(var h=SHA256.Create())return BitConverter.ToString(h.ComputeHash(s)).Replace("-","");}
    internal static string Full(string path){return Path.GetFullPath(path).TrimEnd(Path.DirectorySeparatorChar);}
    internal static void Safe(string path) { for(string p=Full(path);!String.IsNullOrEmpty(p);p=Path.GetDirectoryName(p))if((File.Exists(p)||Directory.Exists(p))&&(File.GetAttributes(p)&FileAttributes.ReparsePoint)!=0)throw new IOException(L.T("No se admiten enlaces ni junctions: ")+p); }
    internal static string Child(string root,string relative){if(String.IsNullOrEmpty(relative)||Path.IsPathRooted(relative)||relative.Contains(":"))throw new InvalidDataException(L.T("Ruta inválida"));string p=Full(Path.Combine(root,relative));if(!p.StartsWith(Full(root)+"\\",StringComparison.OrdinalIgnoreCase))throw new InvalidDataException(L.T("Ruta fuera del destino"));Safe(p);return p;}
    internal static string LegacyStateRoot(string role,string target){return role=="plugin"?Child(target,"data/obs-plugins/obs-playing-next/setup"):Child(target,"setup");}
    internal static string StateRoot(string role,string target){return role=="plugin"&&(ModernInstaller.Applies(target)||ModernInstaller.ForceUninstall)?ModernInstaller.StateRoot(target):LegacyStateRoot(role,target);}
    internal static string DefaultObsRoot(){
        string standard=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),"obs-studio");
        if(File.Exists(Path.Combine(standard,"bin","64bit","obs64.exe")))return standard;
        foreach(string name in new[]{"OBS Studio","OBSStudio"})try{using(var key=Registry.LocalMachine.OpenSubKey("SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\"+name)){string path=key==null?null:key.GetValue("InstallLocation") as string;if(path!=null&&File.Exists(Path.Combine(path,"bin","64bit","obs64.exe")))return path;}}catch(System.Security.SecurityException){}
        return standard;
    }
    internal static string Describe(string target){Validate("plugin",target);var version=FileVersionInfo.GetVersionInfo(Child(target,"bin/64bit/obs64.exe"));return "OBS "+version.ProductVersion+" · "+L.T(ModernInstaller.Applies(target)?(ModernInstaller.IsPortable(target)?"Portable · estructura nueva":"Estructura nueva (OBS 33)"):"Estructura compatible OBS 31 / 32")+"\n"+(ModernInstaller.Applies(target)?ModernInstaller.Root(target):target);}

    internal static void Closed(string role){foreach(string n in role=="plugin"?new[]{"obs64","obs32","obs"}:new[]{"obs-playing-companion"}){var ps=Process.GetProcessesByName(n);bool any=ps.Length>0;foreach(var p in ps)p.Dispose();if(any)throw new IOException(L.T("Cierra ")+(role=="plugin"?"OBS Studio":"Companion")+L.T(" antes de continuar."));}}
    internal static void Validate(string role,string target){if(role!="plugin"&&role!="companion")throw new ArgumentException(L.T("Rol inválido"));Safe(target);if(role=="plugin"){string exe=Child(target,"bin/64bit/obs64.exe");if(!File.Exists(exe))throw new IOException(L.T("Selecciona la carpeta de OBS Studio x64."));var v=FileVersionInfo.GetVersionInfo(exe);if(v.FileMajorPart<31||v.FileMajorPart>33)throw new IOException(L.T("Se requiere OBS Studio 31.x, 32.x o 33.x Windows x64."));using(var s=File.OpenRead(exe))using(var r=new BinaryReader(s)){s.Position=0x3c;int offset=r.ReadInt32();s.Position=offset;if(r.ReadUInt32()!=0x4550||r.ReadUInt16()!=0x8664)throw new IOException(L.T("OBS no es AMD64."));}}else if(String.Equals(Full(target),Full(Path.GetPathRoot(target)),StringComparison.OrdinalIgnoreCase))throw new IOException(L.T("Destino inválido."));}
    internal static void Atomic(string path,byte[] bytes){Safe(path);Directory.CreateDirectory(Path.GetDirectoryName(path));string temp=path+".next-"+Guid.NewGuid().ToString("N");try{File.WriteAllBytes(temp,bytes);if(File.Exists(path)){for(int attempt=0;;attempt++){try{File.Replace(temp,path,null);break;}catch(IOException ex){int code=ex.HResult&0xffff;if(attempt>=10||(code!=32&&code!=33&&code!=1175)||!File.Exists(temp))throw;System.Threading.Thread.Sleep(100);}}}else File.Move(temp,path);}finally{if(File.Exists(temp))File.Delete(temp);}}
    internal static Dictionary<string,byte[]> Payload(string role){var result=new Dictionary<string,byte[]>(StringComparer.OrdinalIgnoreCase);byte[] archive=Resource(role=="plugin"?"native.zip":"companion.zip");using(var m=new MemoryStream(archive))using(var zip=new ZipArchive(m,ZipArchiveMode.Read))foreach(var entry in zip.Entries){if(entry.FullName.EndsWith("/")||entry.FullName.EndsWith("\\"))continue;string name=entry.FullName.Replace('/', '\\');Child(Path.GetTempPath(),name);string relative;
        if(role=="plugin"&&name.StartsWith("compat\\",StringComparison.OrdinalIgnoreCase))continue;
        if(role=="plugin")relative=name.StartsWith("obs-plugins\\",StringComparison.OrdinalIgnoreCase)?name:"data\\obs-plugins\\obs-playing-next\\distribution\\"+name;
        else relative=name;
        if(result.ContainsKey(relative))throw new InvalidDataException(L.T("Entrada duplicada"));using(var s=entry.Open())using(var b=new MemoryStream()){s.CopyTo(b);result.Add(relative,b.ToArray());}
    }
    // Final user launchers replace the receiver-only test presentation.
    if(role=="companion"){
        result.Remove("Abrir receptor de pruebas.cmd");result.Remove("Abrir Companion PC DJ.cmd");result.Remove("GUIA-DOS-PCS.txt");
        result["Abrir OBS Playing Companion.cmd"]=Encoding.ASCII.GetBytes("@echo off\r\nstart \"\" \"%~dp0obs-playing-companion.exe\"\r\n");
    }
    result[role=="plugin"?"data\\obs-plugins\\obs-playing-next\\GUIA.txt":"GUIA.txt"]=Encoding.UTF8.GetBytes("OBS Playing NEXUS "+Version+L.T("\r\nGuía con imágenes: ")+(role=="plugin"?"distribution/docs/companion/README.html":"docs/companion/README.html")+L.T("\r\nPlugin en PC streaming; Companion solo en PC DJ. También funciona localmente sin Companion.\r\nEn el PC DJ pulsa Conectar con OBS. En la fuente de OBS pulsa Conectar Companion.\r\nConfirma la identidad y acepta la solicitud en Companion. Lectura y envio automaticos.\r\nPara este asistente, actualiza plugin y Companion a esta versión.\r\nNo se modifican escenas ni perfiles. Windows limpio y certificación LAN completa pendientes.\r\nInstalación sin firma digital. Conserva fuentes/licencias incluidas.\r\n"));
    return result;}
    // A failed older install can leave its generated guide without state.json.
    // Recover only this known product document; all other unowned files still refuse.
    internal static bool RecoverableGuide(string relative,string path){
        if(!String.Equals(relative,"data\\GUIA.txt",StringComparison.OrdinalIgnoreCase)&&!String.Equals(relative,"data\\obs-plugins\\obs-playing-next\\GUIA.txt",StringComparison.OrdinalIgnoreCase)&&!String.Equals(relative,"GUIA.txt",StringComparison.OrdinalIgnoreCase))return false;
        if(new FileInfo(path).Length>65536)return false;
        return File.ReadAllText(path,new UTF8Encoding(false,true)).StartsWith("OBS Playing NEXUS ",StringComparison.Ordinal);
    }
    internal static bool RecoverableOrphan(string relative,string path){
        if(RecoverableGuide(relative,path))return true;
        string hash=HashFile(path);
        if(RecoveryHashes.Contains(relative,hash))return true;
        bool self=String.Equals(relative,"setup\\Uninstall.exe",StringComparison.OrdinalIgnoreCase)||String.Equals(relative,"data\\obs-plugins\\obs-playing-next\\setup\\Uninstall.exe",StringComparison.OrdinalIgnoreCase);
        return self&&hash==HashFile(Assembly.GetExecutingAssembly().Location);
    }
    internal static bool NeedsQt66(string target){
        string qt=Child(target,"bin/64bit/Qt6Core.dll");
        if(File.Exists(qt)){var v=FileVersionInfo.GetVersionInfo(qt);return v.FileMajorPart==6&&v.FileMinorPart<8;}
        var obs=FileVersionInfo.GetVersionInfo(Child(target,"bin/64bit/obs64.exe"));return obs.FileMajorPart==31&&obs.FileMinorPart==0;
    }
    internal static Dictionary<string,byte[]> PayloadFor(string role,string target){
        var result=Payload(role);if(role!="plugin"||!NeedsQt66(target))return result;
        using(var memory=new MemoryStream(Resource("native.zip")))using(var zip=new ZipArchive(memory,ZipArchiveMode.Read)){
            var entry=zip.Entries.FirstOrDefault(e=>e.FullName.Replace('\\','/')=="compat/qt66/qschannelbackend.dll");if(entry==null)throw new InvalidDataException("Qt 6.6 backend missing");
            using(var input=entry.Open())using(var bytes=new MemoryStream()){input.CopyTo(bytes);result["obs-plugins\\64bit\\playing-qt-plugins\\tls\\qschannelbackend.dll"]=bytes.ToArray();}
        }
        return result;
    }
    internal static InstallState ReadLegacyState(string role,string target){string p=Child(LegacyStateRoot(role,target),"state.json");if(!File.Exists(p))return null;var state=Json.Deserialize<InstallState>(File.ReadAllText(p));if(state==null||state.Product!="OBSPlayingNext"||state.Role!=role||!String.Equals(Full(state.Target),Full(target),StringComparison.OrdinalIgnoreCase))throw new InvalidDataException(L.T("Registro de instalación desconocido"));var allowed=new HashSet<string>(Payload(role).Keys,StringComparer.OrdinalIgnoreCase);allowed.Add(role=="plugin"?"data\\obs-plugins\\obs-playing-next\\setup\\Uninstall.exe":"setup\\Uninstall.exe");var seen=new HashSet<string>(StringComparer.OrdinalIgnoreCase);foreach(var f in state.Files){Child(target,f.Path);if(!allowed.Contains(f.Path)||!seen.Add(f.Path)||f.Hash==null||f.Hash.Length!=64)throw new InvalidDataException(L.T("Registro inválido"));if(f.Original!=null){Child(LegacyStateRoot(role,target),f.Original);if(f.OriginalHash==null||f.OriginalHash.Length!=64)throw new InvalidDataException(L.T("Copia original inválida"));}}return state;}
    internal static InstallState ReadState(string role,string target){return ReadLegacyState(role,target);}
    internal static void Register(string role,string target,bool remove){if(role=="plugin"&&(ModernInstaller.Applies(target)||ModernInstaller.ForceUninstall)){ModernInstaller.Register(target,remove);return;}string key="Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\OBSPlayingNext-"+role+"-"+Hash(Encoding.UTF8.GetBytes(Full(target).ToUpperInvariant())).Substring(0,12); if(remove){using(var existing=Registry.CurrentUser.OpenSubKey(key)){if(existing!=null&&!String.Equals(existing.GetValue("InstallLocation") as string,target,StringComparison.OrdinalIgnoreCase))return;}Registry.CurrentUser.DeleteSubKeyTree(key,false);return;}using(var k=Registry.CurrentUser.CreateSubKey(key)){k.SetValue("DisplayName","OBS Playing NEXUS "+(role=="plugin"?"Plugin":"Companion"));k.SetValue("DisplayVersion",Version);k.SetValue("Publisher","OBS NEXUS / DjEmiMas");k.SetValue("InstallLocation",target);k.SetValue("UninstallString","\""+Child(StateRoot(role,target),"Uninstall.exe")+"\" /uninstall /role "+role+" /target \""+target+"\"");k.SetValue("NoModify",1);k.SetValue("NoRepair",1);}}
    internal static void Install(string role,string target,bool registry,int failAfter=0){using(var gate=new System.Threading.Mutex(false,"Local\\OBSPlayingNext-"+Hash(Encoding.UTF8.GetBytes(Full(target).ToUpperInvariant())))){bool locked=false;try{try{locked=gate.WaitOne(0);}catch(System.Threading.AbandonedMutexException){locked=true;}if(!locked)throw new IOException(L.T("Otra instalación está utilizando esta carpeta."));InstallCore(role,target,registry,failAfter);}finally{if(locked)gate.ReleaseMutex();}}}
    internal static void InstallCore(string role,string target,bool registry,int failAfter){if(role=="plugin"&&ModernInstaller.Applies(target)){ModernInstaller.Install(target,registry,failAfter);return;}target=Full(target);Validate(role,target);Closed(role);string root=StateRoot(role,target);var old=ReadState(role,target);var payload=PayloadFor(role,target);string selfRelative=role=="plugin"?"data\\obs-plugins\\obs-playing-next\\setup\\Uninstall.exe":"setup\\Uninstall.exe";payload[selfRelative]=File.ReadAllBytes(Assembly.GetExecutingAssembly().Location);
        var state=new InstallState{Role=role,Target=target};string generation="backups\\"+DateTime.UtcNow.ToString("yyyyMMdd-HHmmss")+"-"+Guid.NewGuid().ToString("N");var undo=new List<KeyValuePair<string,byte[]>>();
        foreach(var pair in payload){string path=Child(target,pair.Key);var prior=old==null?null:old.Files.FirstOrDefault(f=>String.Equals(f.Path,pair.Key,StringComparison.OrdinalIgnoreCase));if(File.Exists(path)&&prior!=null&&HashFile(path)!=prior.Hash)throw new IOException(L.T("Archivo modificado: ")+pair.Key+L.T(". No se sobrescribirá."));if(prior==null&&File.Exists(path)&&!RecoverableOrphan(pair.Key,path)&&!pair.Key.EndsWith("obs-playing-db.dll",StringComparison.OrdinalIgnoreCase)&&!pair.Key.EndsWith("obs-playing-next.dll",StringComparison.OrdinalIgnoreCase)&&!pair.Key.EndsWith("qschannelbackend.dll",StringComparison.OrdinalIgnoreCase))throw new IOException(L.T("Destino ocupado por un archivo ajeno: ")+pair.Key);}
        // Backups are retained, including former installed versions. Nothing touches OBS scenes.
        byte[] oldState=File.Exists(Child(root,"state.json"))?File.ReadAllBytes(Child(root,"state.json")):null;
        try{int count=0;foreach(var pair in payload){string path=Child(target,pair.Key);byte[] before=File.Exists(path)?File.ReadAllBytes(path):null;undo.Add(new KeyValuePair<string,byte[]>(path,before));var prior=old==null?null:old.Files.FirstOrDefault(f=>String.Equals(f.Path,pair.Key,StringComparison.OrdinalIgnoreCase));string original=prior==null?null:prior.Original;string originalHash=prior==null?null:prior.OriginalHash;if(before!=null){string backup=generation+"\\"+pair.Key;Atomic(Child(root,backup),before);if(prior==null){original=backup;originalHash=Hash(before);}}Atomic(path,pair.Value);if(HashFile(path)!=Hash(pair.Value))throw new IOException(L.T("Checksum de escritura incorrecto"));state.Files.Add(new OwnedFile{Path=pair.Key,Hash=Hash(pair.Value),Original=original,OriginalHash=originalHash});if(failAfter>0&&++count==failAfter)throw new IOException("Injected rollback test");}
            if(role=="companion"&&registry){string desktop=Child(DesktopRoot,"OBS Playing Companion.lnk");byte[] before=File.Exists(desktop)?File.ReadAllBytes(desktop):null;if(old!=null&&old.DesktopPath!=null&&File.Exists(desktop)&&HashFile(desktop)!=old.DesktopHash)throw new IOException(L.T("El acceso directo fue modificado; se conserva."));undo.Add(new KeyValuePair<string,byte[]>(desktop,before));state.DesktopPath=desktop;state.DesktopOriginal=old==null?null:old.DesktopOriginal;state.DesktopOriginalHash=old==null?null:old.DesktopOriginalHash;if(before!=null){string backup=generation+"\\desktop.lnk";Atomic(Child(root,backup),before);if(old==null||old.DesktopPath==null){state.DesktopOriginal=backup;state.DesktopOriginalHash=Hash(before);}}string temp=Child(root,"shortcut-"+Guid.NewGuid().ToString("N")+".lnk");try{Shortcut(temp,target);Atomic(desktop,File.ReadAllBytes(temp));state.DesktopHash=HashFile(desktop);}finally{if(File.Exists(temp))File.Delete(temp);}}
            Atomic(Child(root,"state.json"),Encoding.UTF8.GetBytes(Json.Serialize(state)));if(registry)Register(role,target,false);
        }catch{foreach(var item in Enumerable.Reverse(undo)){if(item.Value==null){if(File.Exists(item.Key))File.Delete(item.Key);}else if(!File.Exists(item.Key)||HashFile(item.Key)!=Hash(item.Value))Atomic(item.Key,item.Value);}if(oldState!=null)Atomic(Child(root,"state.json"),oldState);else if(File.Exists(Child(root,"state.json")))File.Delete(Child(root,"state.json"));throw;}}
    internal static List<string> Uninstall(string role,string target,bool registry){using(var gate=new System.Threading.Mutex(false,"Local\\OBSPlayingNext-"+Hash(Encoding.UTF8.GetBytes(Full(target).ToUpperInvariant())))){bool locked=false;try{try{locked=gate.WaitOne(0);}catch(System.Threading.AbandonedMutexException){locked=true;}if(!locked)throw new IOException(L.T("Otra instalación está utilizando esta carpeta."));return UninstallCore(role,target,registry);}finally{if(locked)gate.ReleaseMutex();}}}
    internal static List<string> UninstallCore(string role,string target,bool registry){if(role=="plugin"&&(ModernInstaller.Applies(target)||ModernInstaller.ForceUninstall))return ModernInstaller.Uninstall(target,registry);target=Full(target);Closed(role);Safe(target);var state=ReadState(role,target);var kept=new List<string>();if(state==null)return kept;string root=StateRoot(role,target);
        // Verify every backup before removing any payload.
        foreach(var f in state.Files)if(f.Original!=null&&(!File.Exists(Child(root,f.Original))||HashFile(Child(root,f.Original))!=f.OriginalHash))throw new IOException(L.T("Falta copia original válida; no se desinstala."));
        if(state.DesktopPath!=null){if(role!="companion"||!String.Equals(Full(state.DesktopPath),Child(DesktopRoot,"OBS Playing Companion.lnk"),StringComparison.OrdinalIgnoreCase))throw new InvalidDataException(L.T("Acceso directo fuera del destino esperado"));if(state.DesktopOriginal!=null&&(!File.Exists(Child(root,state.DesktopOriginal))||HashFile(Child(root,state.DesktopOriginal))!=state.DesktopOriginalHash))throw new IOException(L.T("Copia del acceso directo inválida"));}
        var undo=new List<KeyValuePair<string,byte[]>>();try{foreach(var f in state.Files){string p=Child(target,f.Path);if(File.Exists(p)&&HashFile(p)!=f.Hash){kept.Add(f.Path);continue;}undo.Add(new KeyValuePair<string,byte[]>(p,File.Exists(p)?File.ReadAllBytes(p):null));if(f.Original!=null)Atomic(p,File.ReadAllBytes(Child(root,f.Original)));else if(File.Exists(p))File.Delete(p);}
        if(state.DesktopPath!=null&&File.Exists(state.DesktopPath)){if(HashFile(state.DesktopPath)!=state.DesktopHash)kept.Add("Escritorio/OBS Playing Companion.lnk");else{undo.Add(new KeyValuePair<string,byte[]>(state.DesktopPath,File.ReadAllBytes(state.DesktopPath)));if(state.DesktopOriginal!=null)Atomic(state.DesktopPath,File.ReadAllBytes(Child(root,state.DesktopOriginal)));else File.Delete(state.DesktopPath);}}
        if(registry)Register(role,target,true);File.Delete(Child(root,"state.json"));return kept;
        }catch{foreach(var item in Enumerable.Reverse(undo)){if(item.Value==null){if(File.Exists(item.Key))File.Delete(item.Key);}else if(!File.Exists(item.Key)||HashFile(item.Key)!=Hash(item.Value))Atomic(item.Key,item.Value);}throw;}
    }
}

internal static class Elevation {
    internal static bool CanRequest(string role){using(var identity=System.Security.Principal.WindowsIdentity.GetCurrent())return role=="plugin"&&!new System.Security.Principal.WindowsPrincipal(identity).IsInRole(System.Security.Principal.WindowsBuiltInRole.Administrator);}
    internal static ProcessStartInfo Command(string role,string target,bool remove,string log){
        if(role!="plugin")throw new ArgumentException(L.T("La instalación de Companion es por usuario."));
        Engine.Safe(target);
        return new ProcessStartInfo(Assembly.GetExecutingAssembly().Location,(remove?"/uninstall":"/install")+" /role plugin /target \""+Engine.Full(target)+"\""+(ModernInstaller.Applies(target)||ModernInstaller.ForceUninstall?" /modern":"")+" /elevated /log \""+log+"\""){UseShellExecute=true,Verb="runas"};
    }
    internal static void Execute(string role,string target,bool remove){
        string log=Path.Combine(Path.GetTempPath(),"OBSPlayingNEXUS-elevated-"+Guid.NewGuid().ToString("N")+".txt");
        try{using(var child=Process.Start(Command(role,target,remove,log))){while(!child.WaitForExit(100))Application.DoEvents();if(child.ExitCode!=0){string message=File.Exists(log)?File.ReadLines(log).FirstOrDefault():null;if(message!=null&&message.Contains(": "))message=message.Substring(message.IndexOf(": ")+2);throw new IOException(message??L.T("No se pudo completar la operación con permisos de administrador."));}}}
        finally{try{if(File.Exists(log))File.Delete(log);}catch(IOException){}catch(UnauthorizedAccessException){}}
    }
}

internal sealed class Wizard:Form {
    int roleIndex=0;Button pluginChoice=new Button();Button companionChoice=new Button();TextBox target=new TextBox();Label status=new Label();Label layoutHint=new Label();Button install=new Button();
    internal Wizard(){Text="OBS Playing NEXUS";ClientSize=new Size(850,570);BackColor=Color.FromArgb(13,15,25);ForeColor=Color.White;Font=new Font("Segoe UI",10);StartPosition=FormStartPosition.CenterScreen;FormBorderStyle=FormBorderStyle.FixedDialog;MaximizeBox=false;
        using(var s=new MemoryStream(Engine.Resource("app.ico")))Icon=new Icon(s);
        var art=new PictureBox{Left=0,Top=0,Width=330,Height=570,SizeMode=PictureBoxSizeMode.Zoom,BackColor=Color.Black};using(var s=new MemoryStream(Engine.Resource("branding.png")))art.Image=new Bitmap(s);Controls.Add(art);
        AddLabel("OBS PLAYING NEXUS",365,35,440,35,20);AddLabel(L.T("Instalación · ")+Engine.Version,367,80,440,30,11);AddLabel(L.T("Elige qué instalar en este PC"),367,135,440,30,11);
        pluginChoice.Text=L.T("PC streaming · Plugin OBS");pluginChoice.SetBounds(367,175,215,40);pluginChoice.FlatStyle=FlatStyle.Flat;pluginChoice.Click+=(s,e)=>Choose(0);Controls.Add(pluginChoice);
        companionChoice.Text=L.T("PC DJ · Companion");companionChoice.SetBounds(592,175,215,40);companionChoice.FlatStyle=FlatStyle.Flat;companionChoice.Click+=(s,e)=>Choose(1);Controls.Add(companionChoice);Choose(0);
        AddLabel(L.T("Carpeta de destino"),367,235,440,25,10);target.SetBounds(367,270,330,30);Controls.Add(target);var browse=new Button{Text=L.T("Buscar"),Left=707,Top=269,Width=100,Height=31};browse.Click+=(s,e)=>{using(var d=new FolderBrowserDialog()){d.SelectedPath=target.Text;if(d.ShowDialog()==DialogResult.OK)target.Text=d.SelectedPath;}};Controls.Add(browse);
        layoutHint.SetBounds(367,315,440,95);layoutHint.Font=new Font("Segoe UI",9);Controls.Add(layoutHint);target.TextChanged+=(s,e)=>RefreshLayout();RefreshLayout();
        install.Text=L.T("Instalar");install.SetBounds(367,425,210,42);install.BackColor=Color.FromArgb(72,42,155);install.FlatStyle=FlatStyle.Flat;install.Click+=(s,e)=>Run(false);Controls.Add(install);var remove=new Button{Text=L.T("Desinstalar"),Left=597,Top=425,Width=210,Height=42};remove.Click+=(s,e)=>{if(MessageBox.Show(this,L.T("¿Retirar esta instalación? Se conservarán perfiles y copias anteriores."),Text,MessageBoxButtons.YesNo)==DialogResult.Yes)Run(true);};Controls.Add(remove);
        status.SetBounds(367,480,440,70);Controls.Add(status);
    }
    void AddLabel(string text,int x,int y,int w,int h,int size){Controls.Add(new Label{Text=text,Left=x,Top=y,Width=w,Height=h,Font=new Font("Segoe UI",size)});}
    void Choose(int index){roleIndex=index;pluginChoice.BackColor=index==0?Color.FromArgb(72,42,155):Color.FromArgb(30,34,48);companionChoice.BackColor=index==1?Color.FromArgb(72,42,155):Color.FromArgb(30,34,48);target.Text=index==0?Engine.DefaultObsRoot():Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"OBS NEXUS","OBS Playing Companion");}
    void RefreshLayout(){try{layoutHint.Text=roleIndex==0?Engine.Describe(target.Text):L.T("Companion solo en el PC DJ. Conserva perfiles y dispositivos vinculados.");}catch{layoutHint.Text=L.T("Selecciona la carpeta de OBS Studio x64.");}}
    void Run(bool remove){try{Enabled=false;status.Text=L.T("Comprobando archivos…");Application.DoEvents();string r=roleIndex==0?"plugin":"companion";if(remove){string current=Assembly.GetExecutingAssembly().Location;if(current.StartsWith(Engine.StateRoot(r,target.Text)+"\\",StringComparison.OrdinalIgnoreCase)){Process.Start(new ProcessStartInfo(current,"/uninstall /role "+r+" /target \""+target.Text+"\""){UseShellExecute=true});Close();return;}var kept=Engine.Uninstall(r,target.Text,true);status.Text=L.T("Desinstalación terminada. Archivos modificados conservados: ")+kept.Count;}else{Engine.Install(r,target.Text,true);status.Text=L.T("Instalación terminada. Ya puedes abrir ")+(r=="plugin"?"OBS Studio.":L.T("Companion desde la carpeta elegida."));}}catch(UnauthorizedAccessException ex){if(!Elevation.CanRequest(roleIndex==0?"plugin":"companion")){MessageBox.Show(this,ex.Message,Text);return;}try{status.Text=L.T("Solicitando permisos de administrador…");Application.DoEvents();Elevation.Execute("plugin",target.Text,remove);status.Text=remove?L.T("Desinstalación terminada."):L.T("Instalación terminada. Ya puedes abrir OBS Studio.");}catch(System.ComponentModel.Win32Exception cancelled){if(cancelled.NativeErrorCode==1223)status.Text=L.T("Operación cancelada al solicitar permisos.");else MessageBox.Show(this,cancelled.Message,Text);}catch(Exception failure){MessageBox.Show(this,failure.Message,Text);}}catch(Exception ex){MessageBox.Show(this,ex.Message,Text);}finally{Enabled=true;}}
}
internal static class Program {
    static string Arg(string[] args,string key,string fallback=null){int i=Array.IndexOf(args,key);return i>=0&&i+1<args.Length?args[i+1]:fallback;}
    static int Error(string[] args,Exception ex){string log=Arg(args,"/log");if(log!=null)File.WriteAllText(log,ex.ToString());else MessageBox.Show(ex.Message,"OBS Playing NEXUS");return 1;}
    [STAThread] static int Main(string[] args){AppContext.SetSwitch("Switch.System.IO.UseLegacyPathHandling",false);AppContext.SetSwitch("Switch.System.IO.BlockLongPaths",false);try{string parent=Arg(args,"/wait-parent");if(parent!=null){try{using(var p=Process.GetProcessById(Int32.Parse(parent))){if(!p.WaitForExit(10000))throw new IOException(L.T("El desinstalador anterior sigue abierto."));}}catch(ArgumentException){}}ModernInstaller.ForceUninstall=args.Contains("/modern");Application.EnableVisualStyles();if(args.Contains("/preview")){using(var form=new Wizard()){form.Show();Application.DoEvents();using(var image=new Bitmap(form.Width,form.Height)){form.DrawToBitmap(image,new Rectangle(Point.Empty,image.Size));image.Save(Arg(args,"/preview"));}form.Close();}return 0;}
        string role=Arg(args,"/role","plugin"),target=Arg(args,"/target");if(args.Contains("/install")){Engine.Install(role,target,!args.Contains("/no-registry"));return 0;}
        if(args.Contains("/uninstall")){string location=Assembly.GetExecutingAssembly().Location;if(location.StartsWith(Engine.StateRoot(role,target)+"\\",StringComparison.OrdinalIgnoreCase)){string temp=Path.Combine(Path.GetTempPath(),"OBSPlayingNext-uninstall-"+Guid.NewGuid().ToString("N")+".exe");File.Copy(location,temp);string log=Arg(args,"/log");Process.Start(new ProcessStartInfo(temp,"/uninstall /role "+role+" /target \""+target+"\""+(role=="plugin"&&(ModernInstaller.Applies(target)||ModernInstaller.ForceUninstall)?" /modern":"")+" /wait-parent "+Process.GetCurrentProcess().Id+(args.Contains("/no-registry")?" /no-registry":"")+(log!=null?" /log \""+log+"\"":"")){UseShellExecute=true});return 0;}var kept=Engine.Uninstall(role,target,!args.Contains("/no-registry"));if(!args.Contains("/no-registry"))MessageBox.Show(L.T("Desinstalación terminada. Archivos modificados conservados: ")+kept.Count,"OBS Playing NEXUS");return 0;}
        Application.Run(new Wizard());return 0;
    }catch(UnauthorizedAccessException ex){if(!args.Contains("/elevated")&&!args.Contains("/no-registry")&&Arg(args,"/target")!=null&&(args.Contains("/install")||args.Contains("/uninstall"))&&Elevation.CanRequest(Arg(args,"/role","plugin"))){try{Elevation.Execute("plugin",Arg(args,"/target"),args.Contains("/uninstall"));return 0;}catch(Exception failure){return Error(args,failure);}}return Error(args,ex);}catch(Exception ex){return Error(args,ex);}}
}
