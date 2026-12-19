
(function (module) {

    module.controller('PlayYoutubeVideoCtrl', ['$scope', '$compile', '$http', '$window', '$timeout', '$rootScope', function ($scope, $compile, $http, $window, $timeout, $rootScope) {


        $scope.VideoUrlYoutube = '';

        $rootScope.urlLink = function (videoUrl) {
           // alert(videoUrl);
            $scope.VideoUrlYoutube = videoUrl;

            var videHtml = '<youtube-video video-url="VideoUrlYoutube"></youtube-video>';

            var element = $('#ProfileVideoId').html('').append(videHtml);
            $compile(element.contents())($scope);

            $scope.OpenPlayYoutubeVideoSlider();

        };
      

        $scope.$on('callPlayYoutubeVideoCtrl', function (event, data) {           

            $scope.VideoUrlYoutube = data.ProfileVideoURL;

            var videHtml = '<youtube-video video-url="VideoUrlYoutube"></youtube-video>';

            var element = $('#ProfileVideoId').html('').append(videHtml);
            $compile(element.contents())($scope);

            $scope.OpenPlayYoutubeVideoSlider();

        });

        $scope.OpenPlayYoutubeVideoSlider = function () {
            setTimeout(function () {
                global.slideModalShow('#PlayYoutubeVideoSlider', '.page-header', 'S');
            }, 500);
        };


        $scope.PlayYoutubeVideoSliderCompExp = function () {

            global.slideModalMinMax('#PlayYoutubeVideoSlider', '.page-header', 'S');
        };

        $scope.PlayYoutubeVideoSliderCloseBtn = function () {
            global.slideModalShow('#PlayYoutubeVideoSlider', '.page-header', 'S');
            $('#ProfileVideoId').html("");
        };


    }]);


})(angular.module('PlayYoutubeVideoModule', []));