<?php

use Illuminate\Support\Facades\Route;
use Statamic\Facades\Entry;

Route::get('/', function () {
    $entry = Entry::query()
        ->where('collection', 'pages')
        ->where('slug', 'home')
        ->first();
    abort_unless($entry, 404);
    return (new \Statamic\View\View())
        ->template($entry->template())
        ->layout('layout')
        ->with($entry->toAugmentedArray())
        ->render();
});
