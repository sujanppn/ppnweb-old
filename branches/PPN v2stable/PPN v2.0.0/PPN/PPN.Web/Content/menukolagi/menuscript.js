$(window).ready(function () {

    var window_height = $(window).height();
    $('#cssmenu').css({ "height": window_height - 50 + "px" });

    //calculate the actual height of the cssmenu > ul while it is collapsed
    var cssmenuUlLiHeightSum = 0;
    $('#cssmenu > ul >li').each(function (e) {
        cssmenuUlLiHeightSum += 41;
    });



    //use  to reset menu height so that footer logo remains on the same place
    function resetMenuHeight(requireHeightOfCssmenu) {
        setTimeout(function () {
            var window_height = $(window).height();
            
            $('#cssmenu').css({ "height": window_height - 50 + "px" });
            if (window_height - 182 > requireHeightOfCssmenu) {
                var menulogowrapperHeight = $('#cssmenu').height() - requireHeightOfCssmenu - 30;
                $('.menu-logo-wrapper').height(menulogowrapperHeight);
            } else {
                $('.menu-logo-wrapper').css({'height':'132px;'});
            }
        }, 300);
    }



    //lets give the footerlogo wrapper the required height
    setTimeout(function () {
        resetMenuHeight(cssmenuUlLiHeightSum);
    }, 1000);

    //recalculate the footerlogo wrapper's height while window rotation
    $(window).resize(function () {
        resetMenuHeight(cssmenuUlLiHeightSum);
    });


    //lets call the menu on clicking mybtn
    $('.mybtn').on('click', function (e) {
        e.stopPropagation();
        $('#cssmenu').toggleClass('open');
       // jQuery('.performance-center-wrap').toggleClass('main-content-menu-push');
        jQuery('#sidebar').css({
            'margin-left': '-225px'
        });
    });

    //hiding the menu
    $('body').on('click', function () {
        setTimeout(function () {
            $('#cssmenu').removeClass('open');
            //jQuery('.main-content').removeClass('main-content-menu-push');
        }, 100);
    });

    $('#cssmenu').on('click', function (e) {
        e.stopPropagation();
        setTimeout(function () {
            var cssmenuUlHeight = $('#cssmenu > ul').height();
            resetMenuHeight(cssmenuUlHeight);
        }, 300);
        
    });

    //expanding the sub menus
    $('#cssmenu a').on('click', function (e) {
        $('#cssmenu  a').removeClass('active');
        $(this).addClass('active');
    });

    $('#cssmenu li.active').children('ul').hide();
    $('#cssmenu li.has-sub>a').on('click', function () {

        $(this).removeAttr('href');
        var element = $(this).parent('li');

        if (element.hasClass('open')) {
            element.removeClass('open');
            element.find('li').removeClass('open');
            element.find('ul').slideUp(200);
        }
        else {
            element.addClass('open');
            element.children('ul').slideDown(200);
            element.siblings('li').children('ul').slideUp(200);
            element.siblings('li').removeClass('open');
            element.siblings('li').find('li').removeClass('open');
            element.siblings('li').find('ul').slideUp(200);
        }
    });

    jQuery(function () {
        function responsiveView() {
            var wSize = jQuery(window).width();
            if (wSize <= 768) {
                jQuery('#container').addClass('sidebar-close');
                jQuery('#sidebar > ul').hide();
            }

            if (wSize > 768) {
                jQuery('#container').removeClass('sidebar-close');
                jQuery('#sidebar > ul').show();
            }
        }
        jQuery(window).on('load', responsiveView);
        jQuery(window).on('resize', responsiveView);
    });

});
