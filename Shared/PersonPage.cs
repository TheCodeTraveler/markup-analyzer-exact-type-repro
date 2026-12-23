using CommunityToolkit.Maui.Markup;
using Microsoft.Maui.Controls;

namespace Repro;

// Gap and Control both compile this file

class PersonPage : ContentPage
{
	public PersonPage()
	{
		BindingContext = new PersonViewModel();
		Content = new Label().Bind(Label.TextProperty, static (INamed named) => named.Name);
	}
}
