<%--
  Created by IntelliJ IDEA.
  User: HAN
  Date: 2024-02-08
  Time: 오후 5:19
  To change this template use File | Settings | File Templates.
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<link rel="stylesheet" type="text/css" href="/resources/css/my-story.css"/>

<div class="layout">
    <!-- 왼쪽 사이드바 -->
    <aside class="sidebar">
        <div class="profile">
            <h2 onclick="location.href='/my-story/${storyAdminId}'">${storyInfo['STORY_TITLE']}</h2>
            <img src="${storyInfo['MEM_PROFILE_IMG']}" alt="Profile"/>
        </div>

        <!-- 카테고리 목록 (PC/태블릿 전용) -->
        <nav class="categories">
            <h3>카테고리</h3>
            <ul class="new_mystory_menu_list"></ul>
            </nav>
    </aside>

    <!-- 메인 컨텐츠 -->
    <main class="main">
        <!-- 모바일 전용 가로 스크롤 카테고리 -->
        <nav class="categories-mobile">
            <ul class="new_mystory_menu_list"></ul>
        </nav>

        <c:if test="${noticeListYn ne 'Y'}">
            <!-- 공지사항 -->
            <section class="notice">
                <div class="section-header">
                    <h3>공지사항</h3>
                    <a href="javascript:;" id="notice_more" class="more-btn">더보기 <i
                            class="fa fa-angle-right"></i></a>
                </div>
                <ul class="notice_list"></ul>

                <div class="empty-msg" style="display: none;">
                    <i class="fa fa-info-circle"></i>
                    <p>등록된 공지사항이 없습니다.</p>
                </div>
            </section>
        </c:if>

        <!-- 게시글 목록 -->
        <section class="posts">

            <div class="post-search-bar">
                <div class="search-box">
                    <input type="text"
                           name="searchKeyword"
                           id="searchKeyword"
                           form="myStoryForm"
                           placeholder="게시글 검색"
                           autocomplete="off"/>
                    <button type="button" id="btnSearchStory">검색</button>
                </div>
            </div>


            <div class="section-header">
                <h3>내 게시글</h3>

                <div class="post-toolbar">
                    <c:if test="${editPermYn eq 'Y'}">
                        <a href="javascript:;" onclick="moveEditPage('${editPermId}');"
                           class="more-btn">글쓰기 <i class="fa fa-angle-right"></i></a>
                    </c:if>
                </div>
            </div>

            <form id="myStoryForm">
                <input type="hidden" name="searchAdminId" id="searchAdminId">
                <input type="hidden" name="searchCategoryId" id="searchCategoryId">
                <ul id="myStoryList"></ul>
                <nav class="pagination"></nav>
            </form>
        </section>
    </main>
</div>

<script>
    const memberCategoryList = comm.category.getMemberPublic('${storyAdminId}');
    const myStorylistDataUrl = '/my-story/${storyAdminId}/list';
    const noticeListDataUrl = '/notice/list/data?searchMemId=${storyAdminId}';
    const noticeMoreUrl = '/my-story/${storyAdminId}/notice/list?mystorytitle=${storyInfo['STORY_TITLE']}';
    const paramMemberCategoryName = '${dto['memberCategoryName']}';
    const paramMemberCategoryId = '${dto['memberCategoryId']}';
    const paramCategoryId = '${dto['categoryId']}';
    const myStoryMemberId = '${storyAdminId}';
    const defaultThumbImg = 'https://placehold.co/100x80?text=No+Image';
    let noticeShowCnt = 5;

    const setFormInput = function (formSelector, name, value) {
        const $form = $(formSelector);
        const val = (value === undefined || value === null) ? '' : value;
        const $target = $form.find('input[name="' + name + '"]');
        if ($target.length > 0) {
            $target.val(val);
        } else {
            comm.dom.appendInput(formSelector, name, val);
        }
    };

    const initCategory = function (list) {
        if (list && list.length > 0) {
            list.forEach(function (obj) {
                const li = $('<li></li>');
                const a = $('<a></a>');

                $(a).text(obj['CATEGORY_NM']);
                $(a).attr('href',
                    "/my-story/" + myStoryMemberId + "/" + obj.ID + "?memberCategoryName=" + encodeURIComponent(
                        obj['CATEGORY_NM']));

                if (paramMemberCategoryName == obj['CATEGORY_NM']) {
                    $(a).addClass("on");
                }

                $(li).append(a);
                $(".new_mystory_menu_list").append(li);
            });
        }
    };

    const initMyStory = function (uid, categId) {
        setFormInput('#myStoryForm', "searchMemberCategoryId", categId);

        comm.paging.getList('#myStoryForm', myStorylistDataUrl, function (data) {
            comm.paging.emptyList("#myStoryList");

            if (!data.list || data.list.length === 0) {
                const keyword = ($("#searchKeyword").val() || "").trim();
                const emptyMsg = keyword
                    ? '"' + keyword + '"에 대한 검색 결과가 없습니다.'
                    : '아직 작성된 게시글이 없습니다.';

                const emptyHtml = ''
                    + '<div class="empty-msg">'
                    + '    <i class="fa fa-pencil-square-o"></i>'
                    + '    <p>' + emptyMsg + '</p>'
                    + '</div>';
                $("#myStoryList").append(emptyHtml);
                return;
            }

            for (let i = 0; i < data.list.length; i++) {
                const obj = data.list[i];
                const viewUrl = window.getStoryViewUrl(obj['MEMBER_ID'], obj['ID']);
                const regDate = comm.date.getPastDate(obj['REG_DATE']);
                const thumbImg = obj['THUMBNAIL_IMG_PATH'] ? obj['THUMBNAIL_IMG_PATH'] : defaultThumbImg;

                let listHtml = '';
                listHtml += '<li class="post-item">';
                listHtml += '    <div class="content">';
                listHtml += '        <a href="' + viewUrl + '">' + obj['TITLE'] + '</a>';
                listHtml += '        <span>' + regDate + '</span>';
                listHtml += '    </div>';
                listHtml += '    <div class="thumb">';
                listHtml += '        <img src="' + thumbImg
                    + '" alt="썸네일" onerror="this.src=\'' + defaultThumbImg + '\'">';
                listHtml += '    </div>';
                listHtml += '</li>';

                const $listObj = $(listHtml);
                $listObj.data(obj);

                comm.paging.renderList("#myStoryList", $listObj);
            }
        }, 1, 5, null, true);
    };

    const triggerStorySearch = function () {
        initMyStory(myStoryMemberId, paramMemberCategoryId);
    };

    const moveEditPage = function (editPermId) {
        $("#storyEditForm").remove();
        $("body").append(comm.dom.appendForm("storyEditForm"));
        const form = $("#storyEditForm");
        $(form).attr("action", "/story/write");

        comm.dom.appendInput(form, 'referrerPage', location.pathname + location.search);
        comm.dom.appendInput(form, "editPermId", editPermId);
        comm.dom.appendInput(form, "searchMemberCategoryId", paramMemberCategoryId);
        comm.dom.appendInput(form, "searchCategoryId", paramCategoryId);

        $(form).submit();
    };

    const initNotice = function (id) {
        comm.request({
            url: noticeListDataUrl,
            method: "GET",
            headers: {"Content-type": "application/x-www-form-urlencoded"}
        }, function (data) {
            if (data.code == '0000' && (data.list && data.list.length > 0)) {
                $(".notice_list").empty();

                const showCnt = Math.min(noticeShowCnt, data.list.length);
                for (let i = 0; i < showCnt; i++) {
                    const obj = data.list[i];
                    const li = $('<li class="notice-item"></li>');

                    li.append(
                        '<div class="content"><a href="' + window.getNoticeViewUrl(obj.ID, id)
                        + '">' + obj['TITLE'] + '</a><span>' + (obj['UPT_DATE'] || obj['REG_DATE'])
                        + '</span></div>');

                    $(".notice_list").append(li);
                }
            } else {
                $(".notice .empty-msg").show();
            }
        });

        $("#notice_more").on("click", function () {
            location.href = noticeMoreUrl;
        });
    };

    $(document).on("ready", function () {
        initCategory(memberCategoryList);
        initNotice(myStoryMemberId);
        initMyStory(myStoryMemberId, paramMemberCategoryId);

        $("#btnSearchStory").on("click", function () {
            triggerStorySearch();
        });

        $("#searchKeyword").on("keydown", function (e) {
            if (e.key === "Enter") {
                e.preventDefault();
                triggerStorySearch();
            }
        });

        $(".new_mystory_mobile_menu_btn").click(function () {
            $(".new_mystory_menu_box").toggleClass("on");
        });
    });
</script>