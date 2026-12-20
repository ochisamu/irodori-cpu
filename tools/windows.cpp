// Windows x64 offline entry point for the worker, voice, options and say commands.
#include <cstdio>
#include <filesystem>
#include <stdexcept>
#include <string>
#include <vector>
#include <fcntl.h>
#include <io.h>
#include "models.h"
#include "serve.h"
#include "synthesizer.h"
#include "version.h"
#include "voice.h"

namespace irodori {
std::string model_file(const std::string & path) {
    if (std::filesystem::u8path(path).extension() != ".gguf") throw std::runtime_error("expected a local .gguf model");
    return path;
}

std::string catalog_name(const Synthesizer & synth) {
    if (synth.fixed_steps()) return "irodori-tts-v5-pdd" + std::to_string(synth.default_steps());
    return synth.guided() ? "irodori-tts-v5" : "irodori-tts-v5-mf";
}

std::string info_name(const Gguf & model, const Synthesizer & synth) {
    return synth.fixed_steps() ? catalog_name(synth) : model.str("general.name");
}
}  // namespace irodori

int wmain(int argc, wchar_t ** wide) {
    _setmode(_fileno(stdin), _O_BINARY);
    _setmode(_fileno(stdout), _O_BINARY);
    try {
        std::vector<std::string> args;
        for (int i = 0; i < argc; ++i) args.emplace_back(std::filesystem::path(wide[i]).u8string());
        std::vector<char *> argv;
        for (auto & arg : args) argv.push_back(arg.data());
        argv.push_back(nullptr);
        const std::string cmd = argc > 1 ? args[1] : "";
        if (cmd == "worker" || cmd == "say" || cmd == "options") return irodori::serve(argc, argv.data());
        if (cmd == "voice") return irodori::voice(argc, argv.data());
        if (cmd == "--version") {
            std::puts("irodori-cpu " IRODORI_CPU_VERSION " (Windows x64 offline port)");
            return 0;
        }
        std::fprintf(stderr, "usage: irodori-cpu worker|say|options MODEL.gguf [options] or voice --model MODEL.gguf REF.wav OUT.voice.gguf\n");
        return cmd == "--help" ? 0 : 2;
    } catch (const std::exception & e) {
        std::fprintf(stderr, "error: %s\n", e.what());
        return 1;
    }
}
