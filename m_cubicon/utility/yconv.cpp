#include <iostream>
#include <fstream>
#include <string>
#include <cmath>

using namespace std;

int main(int argc, char *argv[])
{
	if (argc != 3)
	{
		cout << "Usage: " << argv[0] << " <input.ftable> <output.ysc>\n";
		cout << "Where the input is a text file with one harmonic amplitude per line\n";
		cout << "and the output is a Yoshimi script.\n";
		return 1;
	}
	cout << "Converting amplitudes from " << argv[1] << " to Yoshimi script " << argv[2] << endl;

	// Create fstreams for input and output
	ifstream fsource(argv[1]);
	ofstream fdest(argv[2]);
	string cur_line = "";
	unsigned short int harmonic = 0;
	unsigned int last_value = 0;
	float conv_factor = 0;
	float max_value = 0.0;
	float in_values[128];

	// Read the input
	while (getline(fsource, cur_line, '\n'))
	{
		cout << "harmonic[" << harmonic << "] = " << cur_line << endl;
		in_values[harmonic] = stof(cur_line);
		if (in_values[harmonic] != 0.0f)
		{
			last_value = harmonic;
		}
		if (in_values[harmonic] > max_value)
		{
			max_value = in_values[harmonic];
		}

		if (harmonic == 127)
		{
			break;
		}
		harmonic++;
	}
	fsource.close();
	conv_factor = 63.0f / max_value;

	// Now write the output script
	for (unsigned short int index = 0;index<= last_value;index++)
	{
		fdest << "s ha " << (index+1) << " a " << (64 + int(round(in_values[index] * conv_factor))) << endl;
	}
	fdest.close();
	return 0;
}
