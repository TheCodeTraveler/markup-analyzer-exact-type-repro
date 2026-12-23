namespace Repro;

// Differs from Gap only by 'sealed': with no subclass possible, the analyzer can prove that the getter never fits
sealed class PersonViewModel
{
	public string Name { get; set; } = "Ada";
}
