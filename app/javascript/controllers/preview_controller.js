import { Controller } from "@hotwired/stimulus";
import { post } from "@rails/request.js";
import { DirectUpload } from "@rails/activestorage";
 
export default class extends Controller {
  static targets = [
    "editor",
    "editorContent",
    "preview",
    "toggleButton",
    "toolbarButton",
    "imageInput",
    "linkModal",
    "linkText",
    "linkUrl"
  ];
  static values = { url: String, uploadUrl: String };
 
  toggle(event) {
    event.preventDefault();
    if (this.editorTarget.classList.contains("hidden")) {
      this.#togglePane(this.editorTarget, this.previewTarget);
      this.toggleButtonTarget.innerText = "Preview";
      this.#toggleToolbarButtons(false);
    } else {
      post(this.urlValue, {
        body: { content: this.editorContentTarget.value },
        responseKind: "turbo-stream",
      });
      this.#togglePane(this.previewTarget, this.editorTarget);
      this.toggleButtonTarget.innerText = "Write";
      this.#toggleToolbarButtons(true);
    }
  }
 
  #togglePane(show, hide) {
    // Hide one pane and show the other
    show.classList.remove("hidden");
    hide.classList.add("hidden");
  }

  #toggleToolbarButtons(disabled) {
    this.toolbarButtonTargets.forEach((button) => {
      button.disabled = disabled;
      if (disabled) {
        button.classList.add("opacity-50", "cursor-not-allowed");
      } else {
        button.classList.remove("opacity-50", "cursor-not-allowed");
      }
    });
  }

  upload(event) {
    if (!event.clipboardData.files.length) return;
 
    event.preventDefault();
    Array.from(event.clipboardData.files).forEach((file) =>
      this.#uploadFile(file)
    );
  }
 
  #uploadFile(file) {
    const upload = new DirectUpload(file, this.uploadUrlValue);
    upload.create((_error, blob) => {
      const url = `/rails/active_storage/blobs/redirect/${
        blob.signed_id
      }/${encodeURIComponent(blob.filename)}`;
      const link = `![${blob.filename}](${url})\n`;
      // Update editor content
      const start = this.editorContentTarget.selectionStart;
      const end = this.editorContentTarget.selectionEnd;
      this.editorContentTarget.setRangeText(link, start, end);
    });
  }

  applyHeading1(event) {
    event.preventDefault();
    this.#toggleHeading(1);
  }

  applyHeading2(event) {
    event.preventDefault();
    this.#toggleHeading(2);
  }

  applyHeading3(event) {
    event.preventDefault();
    this.#toggleHeading(3);
  }

  applyBulletedList(event) {
    event.preventDefault();
    this.#toggleList("- ");
  }

  applyNumberedList(event) {
    event.preventDefault();
    this.#toggleList("1. ");
  }

  applyBlockquote(event) {
    event.preventDefault();
    this.#toggleBlockquote();
  }

  applyLink(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const selectedText = this.editorContentTarget.value.substring(start, end) || "Link text";
    
    // Store the selection for later use
    this.linkStart = start;
    this.linkEnd = end;
    this.linkSelectedText = selectedText;
    
    // Set initial values in the modal
    this.linkTextTarget.value = selectedText;
    this.linkUrlTarget.value = "https://";
    
    // Focus the URL field
    setTimeout(() => this.linkUrlTarget.focus(), 0);
  }

  openLinkModal(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const selectedText = this.editorContentTarget.value.substring(start, end) || "Link text";
    
    // Store the selection for later use
    this.linkStart = start;
    this.linkEnd = end;
    this.linkSelectedText = selectedText;
    
    // Set initial values in the modal
    this.linkTextTarget.value = selectedText;
    this.linkUrlTarget.value = "https://";
    
    // Show the modal
    this.linkModalTarget.classList.remove("hidden");
    
    // Focus the URL field
    setTimeout(() => this.linkUrlTarget.focus(), 0);
  }

  closeLinkModal(event) {
    if (event) {
      event.preventDefault();
    }
    this.linkModalTarget.classList.add("hidden");
    this.editorContentTarget.focus();
  }

  insertLink(event) {
    event.preventDefault();
    const linkText = this.linkTextTarget.value.trim() || this.linkSelectedText;
    const url = this.linkUrlTarget.value.trim();
    
    if (!url) {
      alert("Please enter a URL");
      return;
    }
    // If the URL is a YouTube link, insert the video's default thumbnail
    // as a linked image: [![alt](thumbnail_url)](video_url)
    const youtubeRegexes = [
      /(?:https?:\/\/)?(?:www\.)?youtu\.be\/([A-Za-z0-9_-]{11})(?:\S*)?/,
      /(?:https?:\/\/)?(?:www\.)?youtube\.com\/watch\?v=([A-Za-z0-9_-]{11})(?:\S*)?/,
      /(?:https?:\/\/)?(?:www\.)?youtube\.com\/embed\/([A-Za-z0-9_-]{11})(?:\S*)?/
    ];

    let videoId = null;
    for (const re of youtubeRegexes) {
      const m = url.match(re);
      if (m && m[1]) {
        videoId = m[1];
        break;
      }
    }

    let markdown;
    if (videoId) {
      const thumbnail = `https://img.youtube.com/vi/${videoId}/hqdefault.jpg`;
      markdown = `[![${linkText}](${thumbnail})](${url})`;
    } else {
      markdown = `[${linkText}](${url})`;
    }

    this.editorContentTarget.setRangeText(markdown, this.linkStart, this.linkEnd, "select");
    this.closeLinkModal();
    this.editorContentTarget.focus();
  }

  applyImage(event) {
    event.preventDefault();
    this.imageInputTarget.click();
  }

  applyVideo(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const selectedText = this.editorContentTarget.value.substring(start, end) || "YouTube video";

    // Store the selection for later use
    this.linkStart = start;
    this.linkEnd = end;
    this.linkSelectedText = selectedText;

    // Prefill modal with selection and YouTube placeholder
    this.linkTextTarget.value = selectedText;
    this.linkUrlTarget.value = "https://youtu.be/";

    // Show the modal
    this.linkModalTarget.classList.remove("hidden");
    setTimeout(() => this.linkUrlTarget.focus(), 0);
  }

  uploadFileInput(event) {
    Array.from(event.target.files).forEach((file) => this.#uploadFile(file));
    event.target.value = "";
  }

  #toggleHeading(level) {
    const start = this.editorContentTarget.selectionStart;
    const value = this.editorContentTarget.value;
    const lineStart = value.lastIndexOf("\n", start - 1) + 1;
    const lineEnd = value.indexOf("\n", start);
    const selectionEnd = lineEnd === -1 ? value.length : lineEnd;
    const lineText = value.substring(lineStart, selectionEnd);
    const strippedLine = lineText.replace(/^#{1,6}\s*/, "");
    const heading = `${"#".repeat(level)} ${strippedLine}`;

    this.editorContentTarget.setRangeText(heading, lineStart, selectionEnd, "select");
    this.editorContentTarget.focus();
  }

  #toggleList(prefix) {
    const start = this.editorContentTarget.selectionStart;
    const value = this.editorContentTarget.value;
    const lineStart = value.lastIndexOf("\n", start - 1) + 1;
    const lineEnd = value.indexOf("\n", start);
    const selectionEnd = lineEnd === -1 ? value.length : lineEnd;
    const lineText = value.substring(lineStart, selectionEnd);
    let newLine;
    if (lineText.startsWith(prefix)) {
      newLine = lineText.substring(prefix.length);
    } else {
      newLine = prefix + lineText;
    }

    this.editorContentTarget.setRangeText(newLine, lineStart, selectionEnd, "select");
    this.editorContentTarget.focus();
  }

  #toggleBlockquote() {
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const value = this.editorContentTarget.value;
    const lineStart = value.lastIndexOf("\n", start - 1) + 1;
    let lineEnd = value.indexOf("\n", end);
    if (lineEnd === -1) lineEnd = value.length;
    const selectedText = value.substring(lineStart, lineEnd);
    const lines = selectedText.split('\n');
    const modifiedLines = lines.map(line => {
      if (line.startsWith("> ")) {
        return line.substring(2);
      } else {
        return "> " + line;
      }
    });
    const newText = modifiedLines.join('\n');
    this.editorContentTarget.setRangeText(newText, lineStart, lineEnd, "select");
    this.editorContentTarget.focus();
  }

  applyTable(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const value = this.editorContentTarget.value;
    const table = "\n| Column 1 | Column 2 | Column 3 |\n| --- | --- | --- |\n| Cell | Cell | Cell |\n| Cell | Cell | Cell |\n";
    this.editorContentTarget.setRangeText(table, start, start, "end");
    this.editorContentTarget.focus();
  }

  applyBold(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const text = `**${this.editorContentTarget.value.substring(start, end)}**`;
    this.editorContentTarget.setRangeText(text, start, end, "select");
    this.editorContentTarget.focus();
  }

  applyItalic(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const text = `*${this.editorContentTarget.value.substring(start, end)}*`;
    this.editorContentTarget.setRangeText(text, start, end, "select");
    this.editorContentTarget.focus();
  }

  applyUnderline(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const text = `<u>${this.editorContentTarget.value.substring(start, end)}</u>`;
    this.editorContentTarget.setRangeText(text, start, end, "select");
    this.editorContentTarget.focus();
  }

  applyStrikethrough(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const text = `~~${this.editorContentTarget.value.substring(start, end)}~~`;
    this.editorContentTarget.setRangeText(text, start, end, "select");
    this.editorContentTarget.focus();
  }

  applyInlineCode(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const text = `\`${this.editorContentTarget.value.substring(start, end)}\``;
    this.editorContentTarget.setRangeText(text, start, end, "select");
    this.editorContentTarget.focus();
  }

  applyCodeBlock(event) {
    event.preventDefault();
    const start = this.editorContentTarget.selectionStart;
    const end = this.editorContentTarget.selectionEnd;
    const value = this.editorContentTarget.value;
    const lineStart = value.lastIndexOf("\n", start - 1) + 1;
    let lineEnd = value.indexOf("\n", end);
    if (lineEnd === -1) lineEnd = value.length;
    const selectedText = value.substring(lineStart, lineEnd);
    const text = `\`\`\`\n${selectedText}\n\`\`\``;
    this.editorContentTarget.setRangeText(text, lineStart, lineEnd, "select");
    this.editorContentTarget.focus();
  }
}