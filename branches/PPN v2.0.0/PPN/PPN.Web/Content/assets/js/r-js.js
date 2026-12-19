function rLoad(loadingClass){

// console.log(loadingClass);
$('.'+loadingClass).addClass("loading");


setInterval(removeLoading,5000);


}

function removeLoading()
{
$('.loading').removeClass('loading');
}



//$('.checkbox-wrapper').click(function(){
    
//	var jObj = ($(this)[0]);
//// console.log($(jObj).attr('data'));

//	if($(jObj).attr('data')=='on')
//	{
//		console.log('on');

//		//$(this).removeClass('on');
//		//$(this).addClass('off');
		

//		//$(this).find('.status-item').html("<span class='fa fa-times'></span> Unavailable </span> ")
//		//$(this).attr('data','off');
//	}
//	else{
//		console.log('off');

//		//$(this).removeClass('off');
//		//$(this).addClass('on');
		

//		//$(this).find('.status-item').html("<span class='fa fa-check'></span> Available </span> ")
//		//$(this).attr('data','on');

//	}
//})




//Tabs
$('.tab-nav').click(function() {
	$('.rtab').hide()
	$('.tab-nav').removeClass('current');
	$(this).addClass('current');
	$(".rtab-" + ($(this).attr('data-tab'))).show();
})

$(document).ready(function(){

})