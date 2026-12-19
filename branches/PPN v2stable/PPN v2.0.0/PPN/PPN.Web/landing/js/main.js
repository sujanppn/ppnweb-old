/* 
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */

$(window).load(function() {
  
    var currentScroll = 0;  
    var targetSections = ['home','features','aboutUs','licensePlans','contact']; 
    $(window).on('scroll', function() {
        // for top header section shrink
        if ($(window).scrollTop() > 130) {
            $('.top-header').css({'max-height':'0px','padding':'0px'});
            if($(window).width()<=880){
                $('.show-hide-control').css({'display':'block'});
            }else{
                 $('.show-hide-control').css({'display':'inline-block'});
            }
            $('.main-header').addClass('top-nav-hidden-state');
        }
        else {
            $('.top-header').css({'max-height':'initial','padding':'5px 0'});
            $('.show-hide-control').css({'display':'none'});           
            $('.main-header').removeClass('top-nav-hidden-state');             
        }
        // detecting scroll top / down event for watching nav state
        var newScroll = $(window).scrollTop();
        if(newScroll > currentScroll){
            // scroll down
            $.each(targetSections,function(k,v){
                if( ($(window).scrollTop() - $('#'+v).offset().top + 150)>0 && ($(window).scrollTop() - $('#'+v).offset().top + 150)<100){
                    var targetNavAttr = v;
                    $('.top-main-nav >li').removeClass('active');
                    $('.top-main-nav >li a[targetId="'+targetNavAttr+'"]').parent().addClass('active');
                }        
            });
        }else{
            // scroll up
             $.each(targetSections,function(k,v){
                if( ($(window).scrollTop()  - $('#'+v+'1').offset().top + 200)>0 &&  ($(window).scrollTop()  - $('#'+v+'1').offset().top + 200)<100){
                    var targetNavAttr = v;0
                    $('.top-main-nav >li').removeClass('active');
                    $('.top-main-nav >li a[targetId="'+targetNavAttr+'"]').parent().addClass('active');
                }
            });
        }
        currentScroll = newScroll;
    });
    // nav-btn scroll
    $('.top-main-nav >li>a:not(.notThisClass) , a.go-to-go').on('click', function (e) {
       // console.log('clicked');
        var parentLi = $(this).parent('li');
        if ($(this).attr('targetId')) {
            e.preventDefault();
            var targetId = $(this).attr('targetId'),
                targetOffset = $('#' + targetId).offset().top;
            body = $("body,html");
            body.stop().animate({ scrollTop: targetOffset - 90 }, '500', function () {
                $('.top-main-nav >li').removeClass('active');
                parentLi.addClass('active');
            });
        }
    });
    $('.bar-smrt-btn').on('click',function(e){
        $(this).toggleClass('clicked');
         if($(window).scrollTop()>130){
            $('.show-hide-control').css({'display':'block'});
        }else{
            $('.show-hide-control').css({'display':'none'});            
        }
        $('.mb-main-nav').stop().slideToggle(400);
    });
    $('.scrollup').on('click', function(e) {
        e.preventDefault();
        $("html, body").stop().animate({scrollTop: 0}, '500', 'swing');
    });
    $('.feature-wrapper').on('click',function(){
        // $('.feature-overlay').slideUp(400);
        // $(this).find('.feature-overlay').stop().slideToggle(400);
    });
    $('#slider').carouFredSel({
        responsive: true,
        width: '100%',
        height: 'auto',
        auto: true,
        mousewheel: false,
        prev: '#prev1',
        next: '#next1',
        swipe: {
            onMouse: false,
            onTouch: true
        },
        items: {
            height: 'auto',
            visible: {
                min: 1,
                max: 1
            }
        },
        scroll: {
            pauseOnHover: true,
            duration: 1000// set the time of the scroll animation.
        }
    });
    new WOW().init();
    // for map zoom on scroll control
    // Disable scroll zooming and bind back the click event
    var onMapMouseleaveHandler = function (event) {
        var that = $(this);
        that.on('click', onMapClickHandler);
        that.off('mouseleave', onMapMouseleaveHandler);
        that.find('iframe').css("pointer-events", "none");
    }
    var onMapClickHandler = function (event) {
        var that = $(this);
        // Disable the click handler until the user leaves the map area
        that.off('click', onMapClickHandler);
        // Enable scrolling zoom
        that.find('iframe').css("pointer-events", "auto");
        // Handle the mouse leave event
        that.on('mouseleave', onMapMouseleaveHandler);
    }
    // Enable map zooming with mouse scroll when the user clicks the map
    $('.contact-map').on('click', onMapClickHandler);
    $(window).resize(function() {
       if($(window).width() >= 881){
           //$('.show-hide-control').css({'display':'inline-block'});
           $('.mb-main-nav').hide();
            $('.bar-smrt-btn').removeClass('clicked');
       }
        if($(window).width() <= 880){
          // $('.show-hide-control').css({'display':'block !important'});
       }
        $('#slider').carouFredSel({
            responsive: true,
            width: '100%',
            height: 'auto',
            auto: true,
            mousewheel: false,
            prev: '#prev1',
            next: '#next1',
            swipe: {
                onMouse: false,
                onTouch: true
            },
            items: {
                height: 'auto',
                visible: {
                    min: 1,
                    max: 1
                }
            },
            scroll: {
                pauseOnHover: true,
                duration: 1000// set the time of the scroll animation.
            }
        });
    });
    

    var winLocation = window.location.hash;
    if (winLocation == '#privacyPolicy') {
        $('#privacyPolicy').modal('show');
    }
    if (winLocation == '#returnPolicy') {
        $('#writtenPolicy').modal('show');
    }
    
    //console.log(winLocation);

});
(function () {

    $('.home-overlay__close').on('click', function () {
        $(this).parent('.home-overlay').fadeOut(400);
    });
    $('.home-overlay').on('click', function () {
        $('.home-overlay').fadeOut(400);
    });
    $('.home-overlay__banner-img >img').on('click', function (e) {
        e.stopPropagation();
    });
    
})();