
(function () {

    angular.module('PlayerModuleSPA')
    .controller('BHAGCtrl', ['$scope', 'API', 'localStorageService', function ($scope, API, localStorageService) {

        var currentYear = new Date().getFullYear();

        $scope._bhagViewModel = {
            BhagId: 0,
            BhagName: "",
            CompletionYearTarget: currentYear,
            UserId: 0
        };

        $scope._newMilestone = {
            BhagMilestoneId: 0,
            BhagMilestoneName: '',
            CompletionYearTarget: currentYear,
            Status: 'N',
            BhagId: 0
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
        // end if parent

        $scope._milestoneList = [];

        var initializeMilestones = function () {
            for (var i = 1; i <= 9; i++) {
                $scope._milestoneList.push({ BhagMilestoneId: 0, BhagMilestoneName: '', CompletionYearTarget: currentYear, Status: 'N', DisplayOrder: i });
            }
        }

        $scope._addMilestone = function () {
            $scope._milestoneList.push({ BhagMilestoneId: 0, BhagMilestoneName: '', CompletionYearTarget: currentYear, Status: 'N', DisplayOrder: $scope._milestoneList.length + 1 });
        };

        $scope.isNewBhag = true;
        var getStatusLookup = function () {
            API.get("/Ddl/GetCommonLookupStatus").then(function (data) {
                $scope.CommonLookupStatusList = data;
            });
        };

        $scope._saveBhag = function () {
            var isModelValid = true;
            if (isModelValid) {
                if (_isParent)
                    $scope._bhagViewModel.UserId = _selectedChildUserId;

                API.post("/PlayerSettings/SaveBhag", JSON.stringify($scope._bhagViewModel)).then(function (data) {
                    getBhagModel();
                });
            }
        }

        $scope._deleteBhag = function (BhagId) {
            if (confirm('Do you want to delete?')) {
                API.delete("/PlayerSettings/DeleteBhag/" + BhagId).then(function (data) {

                });
            }
        };

        var getBhagModel = function () {


            var url = "/PlayerSettings/GetBhagRecord";
            if (_isParent)
                url = "/PlayerSettings/GetBhagRecord?userId=" + _selectedChildUserId;
            API.get(url).then(function (data) {
                if (data.Data) {
                    $scope._bhagViewModel = data.Data;
                    if ($scope._bhagViewModel.BhagId) {
                        getBhagMilestoneList();
                    }
                }
            });
        }
        getBhagModel();
        var displayOrder = 0;
        $scope._saveMilestoneList = function () {
            var displayOrder = 0;
            $scope.bhagMilestone = {
                BhagMilestoneViewModelList: [],
                BhagId: $scope._bhagViewModel.BhagId,
                UserId:0
            }
            $scope.bhagMilestone.BhagMilestoneViewModelList = [];
            angular.forEach($scope._milestoneList, function (obj, key) {
                if (obj.BhagMilestoneName != '' && obj.BhagMilestoneName != null) {
                    displayOrder = displayOrder + 1;
                    $scope.bhagMilestone.BhagMilestoneViewModelList.push({
                        BhagMilestoneId: obj.BhagMilestoneId,
                        BhagMilestoneName: obj.BhagMilestoneName,
                        CompletionYearTarget: obj.CompletionYearTarget,
                        Status: obj.Status,
                        DisplayOrder: displayOrder,
                    })
                }
            });
            var isModelValid = true;
            if (isModelValid) {
                if (_isParent)
                    $scope.bhagMilestone.UserId = _selectedChildUserId;
                API.post("/PlayerSettings/SaveBhagMilestones", JSON.stringify($scope.bhagMilestone)).then(function (data) {
                    getBhagMilestoneList();
                });
            }

        };

        var getBhagMilestoneList = function () {
            API.get("/PlayerSettings/GetBhagMilestone/" + $scope._bhagViewModel.BhagId).then(function (data) {
                var displayOrder = 0;
                $scope._milestoneList = [];
                angular.forEach(data.Data, function (obj, key) {
                    displayOrder = displayOrder + 1;
                    $scope._milestoneList.push({
                        BhagMilestoneId: obj.BhagMilestoneId,
                        BhagMilestoneName: obj.BhagMilestoneName,
                        CompletionYearTarget: obj.CompletionYearTarget,
                        Status: obj.Status,
                        DisplayOrder: displayOrder,
                    })

                });
                if ($scope._milestoneList.length <= 0) {
                    initializeMilestones();
                }
            });
        };

        var rearrangeMilestoneList = function (idx) {
            var len = $scope._milestoneList.length;
            for (var i = idx; i < len; i++) {
                $scope._milestoneList[i].DisplayOrder -= 1;
            }
        }

        var popMilestone = function (displayOrder) {
            var idx = global.getMatchedIndexByObject($scope._milestoneList, 'DisplayOrder', displayOrder);
            $scope._milestoneList.splice(idx, 1);
            rearrangeMilestoneList(idx);
        }

        $scope._deleteBhagMilestone = function (bhagMilestoneId, displayOrder) {
            if (bhagMilestoneId > 0) {
                if (confirm('Do you want to delete?')) {
                    API.delete("/PlayerSettings/DeleteBhagMilestone/" + $scope._bhagViewModel.BhagId + "/" + bhagMilestoneId).then(function (data) {
                        getBhagMilestoneList();
                    });
                }
            }
            else {
                popMilestone(displayOrder);
            }
        };
    }]);

})();