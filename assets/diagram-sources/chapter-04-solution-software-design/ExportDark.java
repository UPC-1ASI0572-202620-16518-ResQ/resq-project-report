import com.structurizr.dsl.StructurizrDslParser;
import com.structurizr.export.plantuml.StructurizrPlantUMLExporter;
import com.structurizr.view.ColorScheme;
import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.charset.StandardCharsets;

/** Exports a component view using the official Structurizr dark color scheme. */
public class ExportDark {
    public static void main(String[] args) throws Exception {
        var parser = new StructurizrDslParser();
        parser.setCharacterEncoding(StandardCharsets.UTF_8);
        parser.parse(new File(args[0]));
        var exporter = new StructurizrPlantUMLExporter(ColorScheme.Dark);
        var diagrams = exporter.export(parser.getWorkspace());
        if (diagrams.size() != 1) throw new IllegalStateException("Expected one component view");
        var definition = diagrams.iterator().next().getDefinition();
        definition = definition.replace("@startuml", "@startuml\n!pragma layout smetana\nskinparam dpi 150\nskinparam defaultFontName Arial\nskinparam shadowing false");
        Files.writeString(Path.of(args[1]), definition, StandardCharsets.UTF_8);
    }
}
