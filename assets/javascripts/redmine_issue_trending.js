import { Controller } from '@hotwired/stimulus';

window.Stimulus.register('trending', class extends Controller {
  changeLimit(e) {
    const url = new URL(window.location.href);
    url.searchParams.set('limit', e.target.value);
    window.location.href = url.toString();
  }

  changeSnapshot(e) {
    const url = new URL(window.location.href);
    if (e.target.value) {
      url.searchParams.set('snapshot_id', e.target.value);
    } else {
      url.searchParams.delete('snapshot_id');
    }
    window.location.href = url.toString();
  }
});
