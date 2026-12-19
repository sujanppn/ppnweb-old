/**
 * @license Copyright (c) 2003-2015, CKSource - Frederico Knabben. All rights reserved.
 * For licensing, see LICENSE.md or http://ckeditor.com/license
 */

CKEDITOR.editorConfig = function( config ) {
	// Define changes to default configuration here. For example:
	// config.language = 'fr';
    // config.uiColor = '#AADC6E';
    config.width = "auto";
    config.height = "auto";
    config.allowedContent = true;
    config.extraAllowedContent = 'pre(*,style)';
    config.removeFormatAttributes = '';
    config.removeFormatTags = ''
};
