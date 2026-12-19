(function (module) {

    module.controller('PlayerImagePreviewCtrl', ['$scope', 'API', '$compile', '$rootScope',
    function ($scope, API, $compile, $rootScope) {

        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }

        var _sportsID = 0;
        $scope._sportsName = '';
        if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
            _sportsID = localStorage['_SelectedSportsId'];
            $scope._sportsName = localStorage['_SelectedSportsName'];
        }

        if (localStorage._UserType == 'Coach') {
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = parseInt(localStorage._OrgSportsId);
                $scope._sportsName = localStorage._OrgSportsName;
            }
        }

        var currentPlayIndex = 0;
        $scope.imgPath = '';
        $scope.currentImageTitle = '';
        $scope.currentImageDescription = '';

        $scope.getProfileImagesList = function (userId, index) {
            API.get('/Library/GetUserProfileImagesByUserId/' + userId + '/' + _sportsID).then(function (data) {
                $scope.listOfImages = data.Data;
                if ($scope.listOfImages && $scope.listOfImages.length > 0) {

                    if (index) {
                        $scope.imgPath = $scope.listOfImages[index].FilePath;
                        $scope.currentImageTitle = $scope.listOfImages[index].FileTitle;
                        $scope.currentImageDescription = $scope.listOfImages[index].Description;

                    } else {

                        $scope.imgPath = $scope.listOfImages[0].FilePath;
                        $scope.currentImageTitle = $scope.listOfImages[0].FileTitle;
                        $scope.currentImageDescription = $scope.listOfImages[0].Description;
                    }


                } else {
                    resetCurrentModel();
                }
            })
        };


        $scope.getProfileImagesByGuIdList = function (guid, _sportsId, index) {
            $scope.listOfImages = [];
            API.get('/Library/GetUserProfileImagesByGuid/' + guid + '/' + _sportsId).then(function (data) {
              
                $scope.listOfImages = data.Data;
                if ($scope.listOfImages && $scope.listOfImages.length > 0) {

                    if (index) {
                        $scope.imgPath = $scope.listOfImages[index].FilePath;
                        $scope.currentImageTitle = $scope.listOfImages[index].FileTitle;
                        $scope.currentImageDescription = $scope.listOfImages[index].Description;

                    } else {

                        $scope.imgPath = $scope.listOfImages[0].FilePath;
                        $scope.currentImageTitle = $scope.listOfImages[0].FileTitle;
                        $scope.currentImageDescription = $scope.listOfImages[0].Description;
                    }
                } else {
                    resetCurrentModel();
                }
            })
        };

        $scope.$on('PreviewProfileImages', function (evt, args) {

            $scope.getProfileImagesList(args.UserId, args.Index);
            global.slideModalShow('#ProfileImagePreviewSlider', '.page-header', 'F');

        });

        $scope.$on('playProfileImagesByUserGuId', function (evt, args) {
          
            $scope.getProfileImagesByGuIdList(args.UserGuidId, args.SportsId, args.PreviewIndex);
            global.slideModalShow('#ProfileImagePreviewSlider', '.page-header', 'F');
        });


        $scope.ProfileImagePreviewSliderCloseBtn = function () {
            global.slideModalShow('#ProfileImagePreviewSlider', '.page-header', 'F');
            $('#ProfileImagePreviewSlider.popupSlide').removeAttr('size')
        };

        $scope.ProfileImagePreviewSliderCompExp = function () {
            global.slideModalMinMax('#UploadProfileVideo', '.page-header', 'L');
        };


        $scope.previewImageInSlider = function (index) {

            currentPlayIndex = index;
            $scope.imgPath = $scope.listOfImages[index].FilePath;
            $scope.currentImageTitle = $scope.listOfImages[index].FileTitle;
            $scope.currentImageDescription = $scope.listOfImages[index].Description;

        };

        $scope.previousPlay = function () {
            currentPlayIndex--;
            if (currentPlayIndex <= 0) {
                $('#PlayPrev1').hide();
                currentPlayIndex = 0;
            }
            if (currentPlayIndex >= 0) {
                $('#PlayNext1').show();
            }

            $scope.previewImageInSlider(currentPlayIndex);
        };

        $scope.nextPlay = function () {
            currentPlayIndex++;
            if (currentPlayIndex == $scope.listOfImages.length) {
                $('#PlayNext1').hide();
                currentPlayIndex = $scope.listOfImages.length - 1;
            }
            if (currentPlayIndex <= $scope.listOfImages.length) {
                $('#PlayPrev1').show();
            }

            $scope.previewImageInSlider(currentPlayIndex);
        };

    }]);
})(angular.module('ProfileImagePreview', []));