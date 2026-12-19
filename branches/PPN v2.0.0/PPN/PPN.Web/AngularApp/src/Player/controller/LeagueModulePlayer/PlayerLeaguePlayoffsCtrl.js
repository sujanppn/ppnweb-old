(function (module) {
    module.controller('PlayerLeaguePlayoffsCtrl', ['$scope', 'API', '$timeout', 'dialogService',
        function ($scope, API, $timeout, dialogService) {

            window.document.title = "Playoffs";

            var _orgId = 0;
            if (localStorage._OrgId && localStorage["_OrgId"] !== "0") {
                _orgId = localStorage._OrgId;
            }

            var _orgSeasonId = 0;
            if (localStorage['_OrgSeasonId'] && localStorage['_OrgSeasonId'] !== '0') {
                _orgSeasonId = parseInt(localStorage['_OrgSeasonId']);
            }
            var _sportsID = 0;
            $scope._sportsName = '';
            if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
                _sportsID = localStorage['_SelectedSportsId'];
                $scope._sportsName = localStorage['_SelectedSportsName'];
            }

            $scope._searchParams = {
                SeasonId: 0,
                SeasonName: ''
            };
            $scope._searchParamsOrg = {
                OrgId: _orgId,
                OrgCode: ''
            };

            //Get Org with League management
            var getLeagueOrgList = function (isInit) {
                API.get('/Organization/GetOrganizationsWithLeagueManagement').then(function (data) {

                    if (data.length > 0) {
                        $scope._lookupLeagueOrgList = data;
                    } else {
                        $scope._lookupLeagueOrgList = [];
                    }

                });

            }; getLeagueOrgList(true);

            //List out season based on org
            $scope.listSeasonsOnOrgChange = function () {
                getOrgSeasonList(true);
            };

            //Get Current and Future Season List
            var getOrgSeasonList = function (isInit) {
                API.get('/Organization/GetOrgSeasonsPublic/' + $scope._searchParamsOrg.OrgCode).then(function (data) {

                    if (data.Data.length > 0) {
                        $scope._lookupSeasonList = data.Data;

                    } else {
                        $scope._lookupSeasonList = [];
                    }

                });

            }; 

            $scope.orgLeagueStandingBySeasonId = function () {

                try { $scope.orgLeagueStandingGrid.dataSource.read(); } catch (ex) { }
            };


            $scope.orgLeagueStandingBySeasonId = function () {
                
                try { $scope.orgLeagueStandingGrid.dataSource.read(); } catch (ex) { }
            };
          


            //Related to playoff images
            $scope.imageTitle = '';
            $scope.imageDescription = '';

            var _media = {
                videos: [],
                videoUrls: [],
                images: [],
                documents: []
            };

            $scope.uploadPlayoffImage = function () {

                global.slideModalShow('#orgLeaguePlayoffImageUploadSlider', '.page-header');
            }


            $scope._imagesConfig = {
                async: {
                    saveUrl: apiURL + "/Library/SaveLeagueBracketImage",
                    autoUpload: false
                },
                error: function (e) {
                    //console.log(e.XMLHttpRequest.responseText);
                },
                select: function (e) {

                    if ((e.files.length + _media.images.length) > 1) {
                        e.preventDefault();
                        alert("Only 1 image can be uploaded at once..");
                    }
                    else {
                        for (var i = 0; i < e.files.length; i++) {
                            if (e.files[i].rawFile.type !== "image/jpeg" && e.files[i].rawFile.type != "image/png") {
                                e.preventDefault();
                                alert("Only .jpg & .png image formats are allowed.");
                                break;
                            }
                            else if (e.files[i].size > 5242880) {
                                e.preventDefault();
                                alert('File upload size limit is 5MB each');
                                break;
                            }
                        }
                    }
                },
                success: onFileUploadSuccess,
                upload: function (e) {
                    e.data = {
                        SeasonId: _orgSeasonId,
                        OrgId: _orgId,
                        FileTitle: $scope.imageTitle,
                        SportsId: _sportsID,
                        Description: $scope.imageDescription,
                    };

                    var xhr = e.XMLHttpRequest;
                    xhr.addEventListener("readystatechange", function (e) {
                        if (xhr.readyState == 1 /* OPENED */) {
                            xhr.setRequestHeader('Authorization', "bearer " + localStorage._Token);
                        }
                    });
                },
                multiple: false,
                showFileList: true,
                files: []
            };

            var onFileUploadSuccess = function (res) {
                //console.log("Upload Success");
                $scope.imageTitle = '';
                $scope.imageDescription = '';
                inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                //Reset all the upload files.
                $(".k-upload-files").remove();
                $(".k-upload-status").remove();
                $(".k-upload.k-header").addClass("k-upload-empty");
                $(".k-upload-button").removeClass("k-state-focused");

                $scope.$apply();
            };

            $scope.PlayoffImageUploadSliderCloseBtn = function () {
                global.slideModalShow('#orgLeaguePlayoffImageUploadSlider', '.page-header', 'M');
                $('#orgLeaguePlayoffImageUploadSlider.popupSlide').removeAttr('size');
            };


            $('#PlayoffImageUploadSliderCompExp').click(function () {
                global.slideModalMinMax('#orgLeaguePlayoffImageUploadSlider', '.page-header');
            });



            $scope.listOfImages = [];
            $scope.getLeagueBracketImagesBySeasonId = function () {
                $scope.listOfImages = [];
                API.get('/Library/GetLeagueBracketImagesBySeasonId/' + $scope._searchParams.SeasonId).then(function (data) {
                    $scope.listOfImages = data.Data;
                })
            }; 

            //open image upload slider
            $scope.openImageUploadSlider = function () {
                $scope.selectedImgCoach = '';
                $scope.cropped.ImgCoach = ' ';
                global.slideModalShow('#uploadProfileImageSlider', '.page-header', 'S');
                $("#fileInputCoach").replaceWith($("#fileInputCoach").val('').clone(true));
                angular.element(document.querySelector("#nameOfSelectedFile")).val("");
                $('nameOfSelectedFile').val(null);
            };

            $scope.uploadProfileImageSliderCompExp = function () {
                global.slideModalMinMax('#uploadProfileImageSlider', '.page-header', 'S');
            };

            $scope.uploadProfileImageSliderCloseBtn = function () {
                global.slideModalShow('#uploadProfileImageSlider', '.page-header');
                $('#uploadProfileImageSlider.popupSlide').attr('size', '');
            };

        }

    ]);
})(angular.module("PlayerModuleSPA"));