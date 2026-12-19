
(function (module) {

    module.controller('OrganizationProfileCtrl',
        ['$scope', 'API', '$location', '$timeout', 'dialogService', '$filter', 'CommonLookupService', 'localStorageService',
            function ($scope, API, $location, $timeout, dialogService, $filter, CommonLookupService, localStorageService) {
                $scope.isShowSharedDocSection = true;

                window.document.title = "Organization";
                var _userId = localStorage["_UserId"];
                // if parent 
                if (localStorage._UserType) {
                    $scope._userType = localStorage._UserType;
                }
                var _selectedChildUserId = 0;
                var _selectedSportsId = 0;
                var _isParent = false;
                if ($scope._userType === "Parent") {
                    _isParent = true;
                    _selectedChildUserId = localStorageService.getSelectdChildUserId();
                    _selectedSportsId = localStorage['_SelectedSportsId'];
                }
                //Get OrganizationList
                $scope._playerOrgList = [];
                var getPlayerOrgList = function () {
                    var userId = _userId;
                    if (_isParent)
                        userId = _selectedChildUserId;
                    API.get('/Organization/PlayerOrganizationListGet/' + userId, { ShowLoader: true }).then(function (data) {
                        data = data.Data;
                        $scope._playerOrgList = [];
                        if (data) {
                            $scope._playerOrgList = data;
                        }
                    }, function (res) {
                        console.log(res);
                    });
                };
                getPlayerOrgList();

                var dummyOrgLogoURL = baseURL + '/WebContent/assets/images/logo-sm.png';
                var dummyOrgBrandImageURL = baseURL + '/WebContent/assets/images/slider/Slider3G.jpg';
                $scope._orgProfile = {};
                $scope.orgSharedFiles = [];
                $scope.getOrgPublicProfile = function (orgId) {

                    $timeout(function () {
                        getOrgSharedFiles(orgId);
                    }, 0);
                    

                    API.get('/OrgPublic/GetOrgPublicProfile/' + orgId, { ShowLoader: true }).then(function (data) {
                        $scope._orgProfile = data.Data;
                        if ($scope._orgProfile.ProfilePhoto) {
                            $scope.orgLogo = $scope._orgProfile.ProfilePhoto;
                        } else {
                            $scope.orgLogo = dummyOrgLogoURL;
                        }
                        if ($scope._orgProfile.BrandImage) {
                            $scope._showBrandImg = true;
                            $scope.orgBrandImage = $scope._orgProfile.BrandImage;
                        }
                        else if ($scope._orgProfile.PrimaryColor) {
                            $scope._showBrandImg = false;
                        }
                        else {
                            $scope._showBrandImg = true;
                            $scope.orgBrandImage = dummyOrgBrandImageURL;
                        }
                        //org public profile slider
                        global.slideModalShow('#orgPublicProfileSlider', '.page-header', 'F');

                        var spbOpenFlag = false;
                        $(document).on('click', 'button.btn.show-more', function () {
                            if (spbOpenFlag) {
                                $('.short-profile__body').css({ 'height': '70px' });
                                $('.short-profile__body').addClass('close-body');
                                $(this).find('i.fa').addClass('fa-chevron-circle-down').removeClass('fa-chevron-circle-up');
                                spbOpenFlag = !spbOpenFlag;
                            } else {
                                $('.short-profile__body').css({ 'height': 'auto' });
                                $('.short-profile__body').removeClass('close-body');
                                $(this).find('i.fa').removeClass('fa-chevron-circle-down').addClass('fa-chevron-circle-up');
                                spbOpenFlag = !spbOpenFlag;
                            }
                        });
                        $(document).on('click', '#orgPublicProfileSliderCloseBtn', function () {
                            $('.short-profile__body').css({ 'height': '70px' });
                            $('.short-profile__body').addClass('close-body');
                            $('button.btn.show-more').find('i.fa').addClass('fa-chevron-circle-down').removeClass('fa-chevron-circle-up');
                            spbOpenFlag = false;
                        });
                        $timeout(function () {
                            if ($scope._orgProfile.OrgIntroduction.length > 0 && $('.short-profile__body >pre').height() > 70) {
                                $('.short-profile__body').addClass('close-body');
                                $('.short-profile__more').css({ 'display': 'block' });
                            } else {
                                $('.short-profile__more').css({ 'display': 'none' });
                                $('.short-profile__body').removeClass('close-body');
                            }
                        }, 1000);

                    });
                };
                $scope.orgPublicProfileSliderCompExp = function () {
                    global.slideModalMinMax('#orgPublicProfileSlider', '.page-header', 'F');
                };

                $scope.orgPublicProfileSliderCloseBtn = function () {
                    global.slideModalShow('#orgPublicProfileSlider', '.page-header', 'F');
                };
                var getOrgSharedFiles = function (orgId) {
                    var url = '/organization/GetOrgSharedFiles/' + orgId;
                    if (_isParent)
                        url = '/organization/GetOrgSharedFiles/' + orgId + '/' + _selectedChildUserId;
                    API.getWithParams(url).then(function (data) {
                        data = data.Data;
                        $scope.orgSharedFiles = data;
                    });
                };
            }]);

})(angular.module('PlayerModuleSPA'));