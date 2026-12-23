using System.Reflection;
using Microsoft.Maui.Controls;
using Repro;

var mauiVersion = typeof(Label).Assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>()?.InformationalVersion.Split('+')[0];
Console.WriteLine($"Microsoft.Maui.Controls {mauiVersion}, .NET {Environment.Version}");

Console.WriteLine();
Console.WriteLine("  Built:    a page that sets BindingContext = new PersonViewModel() and binds a getter that takes INamed");
Console.WriteLine("  Expected: a build error, MCTM001, because PersonViewModel doesn't implement INamed");

var didThrow = false;
try
{
	_ = new PersonPage();
	Console.WriteLine("  Happened: the build passed and the page was created");
}
catch (InvalidOperationException exception) when (exception.Message.Contains("has a typed binding for a BindingContext of type", StringComparison.Ordinal))
{
	didThrow = true;

	// The rest of the message is advice on how to fix it
	var firstSentence = exception.Message.Split(". ")[0];
	Console.WriteLine("  Happened: the build passed, then creating the page threw InvalidOperationException:");
	Console.WriteLine($"            {firstSentence}");
}

Console.WriteLine();
Console.WriteLine(didThrow
	? "RESULT: the page compiled with no MCTM001 or MCTM002, then threw at run time"
	: "RESULT: the page did not throw");

return didThrow ? 0 : 1;
