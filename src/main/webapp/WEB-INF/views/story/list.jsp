<%--
  Created by IntelliJ IDEA.
  User: HAN
  Date: 2024-02-04
  Time: 오후 6:35
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<link rel="stylesheet" type="text/css" href="/resources/css/story-list.css"/>


<div class="container">
    <main>
        <section class="title-area">
            <h1 class="page-title">스토리</h1>
        </section>
        <section class="search-area">
            <div class="search-message">
                <p>다양한 이야기를 공유해보세요</p>
            </div>

            <form name="searchForm" id="searchForm">
                <div class="search-group">
                    <div class="search-box">
                        <input type="text" id="keyword" placeholder="키워드 입력"/>

                        <button type="button" id="searchBtn" class="search-button" aria-label="검색">
                            <i class="fa fa-search"></i>
                        </button>
                    </div>

                </div>
            </form>
        </section>

        <section class="category-tabs category_tab_area"></section>

        <section class="story-list-box"></section>
        <nav class="pagination"></nav>
        <div class="prev-period-area"></div>
    </main>
</div>

<script>
    const SEARCH_CATEGORY_ID = '${searchCategoryId}';
    const SEARCH_KEYWORD = '${searchKeyword}';
    const RAW_CATEGORY_LIST = comm.category.get() || [];
    const CATEGORY_LIST = [{ID: '', CATEGORY_NM: '전체'}, ...RAW_CATEGORY_LIST];
    const listUrl = '/story/list/data';

    // 현재 키워드 검색에 사용 중인 날짜 구간 상태
    let searchDateRange = {
        startDate: '',
        endDate: ''
    };

    const formatDateTime = function (date) {
        const pad = (n) => String(n).padStart(2, '0');
        return date.getFullYear() + '-' +
            pad(date.getMonth() + 1) + '-' +
            pad(date.getDate()) + ' ' +
            pad(date.getHours()) + ':' +
            pad(date.getMinutes()) + ':' +
            pad(date.getSeconds());
    };

    const startOfDay = function (date) {
        const d = new Date(date.getTime());
        d.setHours(0, 0, 0, 0);
        return d;
    };

    const nextDayStart = function (date) {
        const d = startOfDay(date);
        d.setDate(d.getDate() + 1);
        return d;
    };

    // endDateObj(00:00:00 기준)를 상한(<)으로 하는 1년 구간 [startDate, endDate) 생성
    const buildOneYearRange = function (endDateObj) {
        const end = startOfDay(endDateObj);
        const start = startOfDay(end);
        start.setFullYear(start.getFullYear() - 1);

        return {
            startDate: formatDateTime(start),
            endDate: formatDateTime(end)
        };
    };

    const resetSearchDateRange = function (keyword) {
        if (!keyword) {
            searchDateRange = {startDate: '', endDate: ''};
            return;
        }
        // 오늘 글까지 포함하기 위해 내일 00:00:00 미만으로 설정
        searchDateRange = buildOneYearRange(nextDayStart(new Date()));
    };

    const moveToPreviousYearRange = function () {
        if (!searchDateRange.startDate) {
            return;
        }
        const prevEnd = new Date(searchDateRange.startDate.replace(' ', 'T'));
        searchDateRange = buildOneYearRange(prevEnd);
    };

    const renderPrevYearButton = function ({keyword, categoryId, pageNo, listNo, totalCnt}) {
        const $area = $(".prev-period-area");
        $area.empty();

        if (!keyword || !searchDateRange.startDate) {
            return;
        }

        const totalPage = Math.ceil(totalCnt / listNo);
        if (totalPage === 0 || pageNo >= totalPage) {
            const $btn = $('<button type="button" class="btn-prev-year">이전 1년 기간 검색</button>');
            $btn.on("click", function () {
                moveToPreviousYearRange();
                defaultList({
                    categoryId: categoryId,
                    keyword: keyword,
                    startDate: searchDateRange.startDate,
                    endDate: searchDateRange.endDate
                });
            });
            $area.append($btn);
        }
    };


    const initCategory = function () {
        CATEGORY_LIST.forEach(function (obj, idx) {
            const id = obj['ID'];
            const nm = obj['CATEGORY_NM'];

            $('.category_tab_area').append(
                `<button class="category-tab \${idx == 0?'active':''}" data-category="\${id}" onclick="searchTab(this)">\${nm}</button>`);
        });
    }

    const searchTab = function (tab) {
        $(".category-tab").removeClass("active")
        $(tab).addClass("active")

        $("#keyword").val("");
        searchDateRange = {startDate: "", endDate: ""};


        defaultList({categoryId: tab.dataset.category});
    }

    const initKeywordSearch = function () {
        $("#searchBtn").on("click", function () {
            const keyword = $("#keyword").val().trim();

            resetSearchDateRange(keyword);
            defaultList({
                categoryId: '',
                keyword: keyword,
                startDate: searchDateRange.startDate,
                endDate: searchDateRange.endDate
            });
        });

        $("#keyword").on("keypress", function (e) {
            if (e.keyCode == 13) {
                $("#searchBtn").click();
                return false;
            }
        });
    }

    const recommendedList = function (id) {
        const categoryId = id;

        comm.request({
            form: $("#RecommendedListForm" + id)
            , url: listUrl
            , method: "GET"
            , headers: {"Content-type": "application/x-www-form-urlencoded"}
        }, function (data) {
            $("#RecommendedDataList" + id).empty();

            for (let i = 0; i < data.list.length; i++) {
                let obj = data.list[i];
                let listHtml = '';
                // let listNum = ((data.vo.pageNo - 1) * data.vo.listNo) + (i + 1);

                listHtml += '<li>';
                listHtml += '    <a href="' + window.getStoryViewUrl(obj['MEMBER_ID'], obj['ID'],
                    categoryId) + '">';
                listHtml += '<div>' + window.getImgTagStr(obj['THUMBNAIL_IMG_PATH']) + '</div>';
                listHtml += '        <strong>' + obj['TITLE'] + '</strong>';
                listHtml += '        <span>';

                if (!obj.SUMMARY) {
                    obj.SUMMARY = '';
                }

                if (obj.SUMMARY.length < 100) {
                    listHtml += obj.SUMMARY;
                } else {
                    listHtml += (obj.SUMMARY || '').substring(0, 100) + ' ...';
                }

                listHtml += '        </span>';
                listHtml += '    </a>';
                listHtml += '    <div class="story_key">';

                if (obj.TAGS) {
                    let tag_arr = obj.TAGS.split(',');

                    tag_arr.forEach(function (tag) {
                        listHtml += '        <a href="javascript:;">#' + tag.trim() + '</a>';
                    })
                }
                listHtml += '    </div>';
                listHtml += '    <div class="story_key">';

                listHtml += '        <span>' + comm.date.getPastDate(obj.REG_DATE) + '</span>';
                listHtml += '        <span>공감 ' + obj.LIKE_CNT + '</span>';
                listHtml += '        <em>by ' + obj.NICKNAME + '</em>';

                // listHtml += '        <a href="javascript:;">#컬처</a>';
                // listHtml += '        <a href="javascript:;">#영화</a>';
                // listHtml += '        <a href="javascript:;">#영화컬처</a>';
                listHtml += '    </div>';
                listHtml += '</li>';
                listHtml = $(listHtml);

                $(listHtml).data(obj);

                $("#RecommendedDataList" + id).append(listHtml);
            }
        });
    }


    const defaultList = function ({categoryId, keyword, startDate = '', endDate = ''}, callback) {

        const trimmedKeyword = (keyword || '').trim();
        const useDateRange = trimmedKeyword !== '';

        comm.paging.getList({
            SortByRecommendationYn: "NN",
            searchCategoryId: categoryId,
            searchKeyword: trimmedKeyword,
            searchStartDate: useDateRange ? startDate : '',
            searchEndDate: useDateRange ? endDate : ''
        }, listUrl, function (data) {
            $(".story-list-box").empty();
            for (let i = 0; i < data.list.length; i++) {
                let obj = data.list[i];

                if (!obj.SUMMARY) {
                    obj.SUMMARY = '';
                }

                const summary = obj.SUMMARY.length < 100 ? obj.SUMMARY : (obj.SUMMARY || '').substring(0,
                    100) + ' ...'
                const image = window.getImgTagStr(obj['THUMBNAIL_IMG_PATH'], "story-thumbnail");

                let listHtml = `
                    <div class="story-card" onclick="location.href='\${window.getStoryViewUrl(obj['MEMBER_ID'], obj['ID'], categoryId)}'">
                        <div class="story-content">
                            <h2 class="story-title">\${obj.TITLE}</h2>
                            <p class="story-summary">\${summary}</p>
                            <div class="story-meta">
                                <span class="author">by \${obj.NICKNAME}</span>
                                <span class="date">\${obj.REG_DATE}</span>
                            </div>
                        </div>
                        <div class="story-image">
                            \${image}
                        </div>
                    </div>

                `;

                listHtml = $(listHtml);
                $(listHtml).data(obj);

                $(".story-list-box").append(listHtml);
            }

            // 키워드 검색일 때 현재 구간 끝(또는 결과 0건)이면 이전 1년 구간 버튼 노출
            renderPrevYearButton({
                keyword: trimmedKeyword,
                categoryId: categoryId,
                pageNo: Number(data?.dto?.pageNo || 1),
                listNo: Number(data?.dto?.listNo || 20),
                totalCnt: Number(data?.dto?.totalCnt || 0)
            });

            if (callback) {
                callback();
            }
        }, null, null, null, true);
    }

    const appendTab = function (id, target) {
        let tabId = 'tabObj_' + id;
        let tabHtml = '';

        tabHtml += '<div class="obj" id="' + tabId + '">';
        tabHtml += '<a href="javascript:;" class="btn_story2"></a>';
        tabHtml += '</div>';

        $(target).append(tabHtml);

        return $("#" + tabId, target);
    }

    $(document).on("ready", function () {
        initCategory();
        initKeywordSearch();
        defaultList({categoryId: SEARCH_CATEGORY_ID || ''});

        if (SEARCH_CATEGORY_ID && SEARCH_KEYWORD) {
            $("#keyword").val(SEARCH_KEYWORD);
            $("#searchBtn").click();
        }
    })

</script>
