
(function (module) {


    module.controller('TopTenCollegeUniversityCtrl', ['$scope', 'API', 'localStorageService', function ($scope, API, localStorageService) {

        $scope.CollegeUniversity = {
            CollegeChoiceId: '0',
            CollegeName: '',
            CollegePriority: '1',
            FinancialAid: '',
            MajorSubject: '',
            VisibilityMode: '1',
            UserId: 0
        };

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

        $scope.AddTopTenCollege = function () {
            $scope.modelErrors = [];
            $scope.TitleName = "Add Top 10 Universities";
            _CleanTopTenCollege();
            //  $("#add-top10").modal('show');
            global.slideModalShow('#UniversityInformationSlider', '.page-header', 'M');
        }

        $scope.UniversityInformationSliderCloseBtn = function () {

            global.slideModalShow('#UniversityInformationSlider', '.page-header', 'M');
            $('#UniversityInformationSlider.popupSlide').removeAttr('size');

        };

        $scope.UniversityInformationSliderCompExp = function () {
            global.slideModalMinMax('#UniversityInformationSlider', '.page-header', 'M');
        };

        var _CleanTopTenCollege = function () {
            $scope.modelErrors = [];
            $scope.CollegeUniversity = {};
            $scope.CollegeUniversity.CollegeChoiceId = '0';
            $scope.CollegeUniversity.CollegePriority = '1';
            $scope.CollegeUniversity.VisibilityMode = ($scope.GetVisibilityModeList.length > 0) ? $scope.GetVisibilityModeList[0].Id : '';
        };


        var GetChoiseCollegeList = function () {
            var url = "/Profile/GetCollegeChoice/" + 0;
            if (_isParent)
                url = "/Profile/GetCollegeChoice/" + _selectedChildUserId;
            API.get(url).then(function (data) {
                if (data && data['Data']) {
                    $scope.GetCollegeList = data['Data'];
                }
            });
        }

        var getvisibilityMode = function () {
            API.get("/Values/GetVisibilityModes").then(function (data) {
                $scope.GetVisibilityModeList = data;
                $scope.CollegeUniversity.VisibilityMode = ($scope.GetVisibilityModeList.length > 0) ? $scope.GetVisibilityModeList[0].Id : '';
            });
        }

        getvisibilityMode();
        GetChoiseCollegeList();

        $scope.close = function () {
            _CleanTopTenCollege();
        }
        $scope.saveTopTenCollege = function () {
            var isModelValid = true;
            if (isModelValid) {
                if (_isParent)
                    $scope.CollegeUniversity.UserId = _selectedChildUserId;
                API.post("/Profile/SaveCollegeChoice", JSON.stringify($scope.CollegeUniversity)).then(function (data) {
                    $("#add-top10").modal('hide');
                    _CleanTopTenCollege();
                    GetChoiseCollegeList();
                    global.slideModalShow('#UniversityInformationSlider', '.page-header');
                    $('#UniversityInformationSlider.popupSlide').removeAttr('size');
                });
            }
        }

        $scope.updateTotenCollege = function (ObjCollege) {
            $scope.TitleName = "Edit Top 10 Universities";
            angular.copy(ObjCollege, $scope.CollegeUniversity);
            global.slideModalShow('#UniversityInformationSlider', '.page-header', 'M');
        }

        $scope.deleteCollegeChoise = function (CollegeChoiceId) {
            if (confirm('Do you want to delete?')) {
                API.delete('/Profile/DelCollegeChoice/' + CollegeChoiceId).then(function (data) {
                    GetChoiseCollegeList();
                });
            }
        }


    }]);

})(angular.module('PlayerModuleSPA'));
