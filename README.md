# markup-analyzer-exact-type-repro

CommunityToolkit.Maui.Markup has two analyzer rules, `MCTM001` and `MCTM002`. They turn a typed binding that takes the wrong `BindingContext` type into a build error. With `BindingContext = new PersonViewModel()`, they don't report a getter that takes an interface `PersonViewModel` doesn't implement, unless the class is `sealed`. The app builds with no warnings, then throws `InvalidOperationException` when the page is created.

Bug report: [CommunityToolkit/Maui.Markup#599](https://github.com/CommunityToolkit/Maui.Markup/issues/599)

## Run it

```shell
git clone --recurse-submodules https://github.com/TheCodeTraveler/markup-analyzer-exact-type-repro && cd markup-analyzer-exact-type-repro && ./verify.sh
```

You need a .NET 11 SDK (11.0.1xx) and bash. On Windows, use Git Bash (not tested yet). You don't need a .NET MAUI workload, a device or an emulator.

## The mistake

The getter takes `INamed`. `PersonViewModel` has a `Name`, but doesn't implement `INamed`.

```csharp
interface INamed
{
	string Name { get; }
}

class PersonViewModel
{
	public string Name { get; set; } = "Ada";
}

class PersonPage : ContentPage
{
	public PersonPage()
	{
		BindingContext = new PersonViewModel();
		Content = new Label().Bind(Label.TextProperty, static (INamed named) => named.Name);
	}
}
```

The object is made with `new PersonViewModel()`, so it can't be a subclass that implements `INamed`.

## Expected and actual

Both projects compile the same page, [`Shared/PersonPage.cs`](Shared/PersonPage.cs).

| Project | `PersonViewModel` | Expected | Actual |
|---|---|---|---|
| `Gap` | `class` | build error `MCTM001` | builds with 0 warnings, then throws `InvalidOperationException` |
| `Control` | `sealed class` | build error | 1 `MCTM001` error |

`Control` shows that the analyzer is on. `verify.sh` exits with 0 only when both actual results happen. [CI](../../actions/workflows/repro.yml) runs the same script.

## The analyzer stays silent on purpose

When it can't prove the type, it reports nothing, because a false report would break the build of correct code. So this is a missing check, not a wrong report.

The analyzer [reports only a type that no object of the `BindingContext`'s type could be](https://github.com/CommunityToolkit/Maui.Markup/blob/211986b4d731f798389515c433184f1968e584e6/src/CommunityToolkit.Maui.Markup.Analyzers/TypedBindingContextTypeAnalyzer.cs#L96-L99). A subclass of `PersonViewModel` could implement `INamed`, so it stays silent. It doesn't use the fact that `new PersonViewModel()` makes exactly that class.

## Versions

- [CommunityToolkit/Maui.Markup](https://github.com/CommunityToolkit/Maui.Markup) at [`211986b`](https://github.com/CommunityToolkit/Maui.Markup/commit/211986b4d731f798389515c433184f1968e584e6) on `main`, as a submodule. The analyzer isn't in a NuGet release yet.
- `Microsoft.Maui.Controls` 11.0.20 on `net11.0` (set by Maui.Markup)
- .NET SDK 11.0.100 or a later 11.0.1xx patch (`global.json`)

To try the newest `main`: run `git submodule update --remote`, then `./verify.sh`. When the analyzer reports this mistake, `Gap` no longer builds and the script exits with 1.
